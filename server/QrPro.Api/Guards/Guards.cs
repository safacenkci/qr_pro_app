using System.Net;

namespace QrPro.Api.Guards;

/// <summary>
/// İstemci IP'si. Konteyner yalnızca 127.0.0.1'e bağlıdır, gelen her bağlantı nginx'tendir; nginx
/// X-Forwarded-For ve X-Real-IP'yi gerçek istemci adresiyle (<c>$remote_addr</c>) doldurur.
/// Sıra: X-Forwarded-For'un SON girdisi; yoksa X-Real-IP; o da yoksa bağlantının adresi. Son girdi, nginx
/// <c>$proxy_add_x_forwarded_for</c> kullansa bile nginx'in eklediği adrestir; ilk girdi ise istemcinin
/// kendi gönderdiği başlıktan gelebilir (her istekte başka IP uydurup hız sınırını aşmak). IP olarak
/// çözülemeyen değer (çöp, aşırı uzun metin) yok sayılır.
/// </summary>
public static class ClientIp
{
    public static string Resolve(HttpContext context)
    {
        var forwarded = context.Request.Headers["X-Forwarded-For"].ToString();
        if (forwarded.Length > 0 && Parse(forwarded[(forwarded.LastIndexOf(',') + 1)..]) is { } last)
        {
            return last;
        }
        if (Parse(context.Request.Headers["X-Real-IP"].ToString()) is { } real)
        {
            return real;
        }
        var remote = context.Connection.RemoteIpAddress;
        return remote is null ? "unknown" : Normalize(remote);
    }

    /// <summary>
    /// Hız sınırı anahtarı: IPv4 adresin kendisi, IPv6 adresin /64 öneki (tek bir abonelik/cihaz genellikle
    /// bütün bir /64 alır; içinde adres değiştirerek sınırı aşmak mümkün olmasın).
    /// </summary>
    public static string RateLimitKey(string ip)
    {
        if (!IPAddress.TryParse(ip, out var address)
            || address.AddressFamily != System.Net.Sockets.AddressFamily.InterNetworkV6)
        {
            return ip;
        }
        var bytes = address.GetAddressBytes();
        Array.Clear(bytes, 8, 8);
        return new IPAddress(bytes) + "/64";
    }

    /// <summary>"1.2.3.4", "1.2.3.4:5678", "2001:db8::1", "[2001:db8::1]:443" biçimlerini kabul eder.</summary>
    private static string? Parse(string value)
    {
        var text = value.Trim();
        if (text.Length is 0 or > 64)
        {
            return null;
        }
        if (IPAddress.TryParse(text, out var address))
        {
            return Normalize(address);
        }
        return IPEndPoint.TryParse(text, out var endPoint) ? Normalize(endPoint.Address) : null;
    }

    private static string Normalize(IPAddress address)
    {
        if (address.IsIPv4MappedToIPv6)
        {
            return address.MapToIPv4().ToString();
        }
        // IPv6 bölge eki ("%eth0") anahtara girmesin.
        return address.AddressFamily == System.Net.Sockets.AddressFamily.InterNetworkV6 && address.ScopeId != 0
            ? new IPAddress(address.GetAddressBytes()).ToString()
            : address.ToString();
    }
}

/// <summary>Gövdeyi en çok <c>MAX_BODY_BYTES</c> bayta kadar belleğe alır; aşılırsa 413 döner (bütün yollar).</summary>
public sealed class BodySizeLimitMiddleware(RequestDelegate next, AppSettings settings)
{
    public async Task InvokeAsync(HttpContext context)
    {
        var max = settings.MaxBodyBytes;
        if (context.Request.ContentLength is { } length && length > max)
        {
            await Json.WriteAsync(context, StatusCodes.Status413PayloadTooLarge, """{"error":"payload_too_large"}""");
            return;
        }

        var buffer = new MemoryStream();
        var chunk = new byte[4096];
        int read;
        while ((read = await context.Request.Body.ReadAsync(chunk, context.RequestAborted)) > 0)
        {
            if (buffer.Length + read > max)
            {
                await Json.WriteAsync(context, StatusCodes.Status413PayloadTooLarge,
                    """{"error":"payload_too_large"}""");
                return;
            }
            buffer.Write(chunk, 0, read);
        }
        buffer.Position = 0;
        context.Request.Body = buffer;
        await next(context);
    }
}

/// <summary>
/// <c>/v1/</c> ile başlayan yollarda IP (IPv6: /64) başına kayan 60 saniyelik pencerede en çok <c>RATE_LIMIT_PER_MINUTE</c>
/// istek (bellek içi). Aşılırsa 429 ve Retry-After.
/// </summary>
public sealed class RateLimitMiddleware(RequestDelegate next, AppSettings settings, TimeProvider time)
{
    private const string PathPrefix = "/v1/";
    private static readonly TimeSpan Window = TimeSpan.FromSeconds(60);

    private readonly Dictionary<string, Queue<long>> _hits = new();
    private readonly Lock _lock = new();
    private long _lastSweep = time.GetTimestamp();

    public async Task InvokeAsync(HttpContext context)
    {
        if (context.Request.Path.Value?.StartsWith(PathPrefix, StringComparison.Ordinal) == true)
        {
            var (allowed, retryAfter) = Allow(ClientIp.RateLimitKey(ClientIp.Resolve(context)));
            if (!allowed)
            {
                context.Response.Headers.RetryAfter = retryAfter.ToString();
                await Json.WriteAsync(context, StatusCodes.Status429TooManyRequests, """{"error":"rate_limited"}""");
                return;
            }
        }
        await next(context);
    }

    private (bool Allowed, int RetryAfter) Allow(string ip)
    {
        var now = time.GetTimestamp();
        lock (_lock)
        {
            if (time.GetElapsedTime(_lastSweep, now) > Window)
            {
                Sweep(now);
            }
            if (!_hits.TryGetValue(ip, out var hits))
            {
                hits = new Queue<long>();
                _hits[ip] = hits;
            }
            while (hits.Count > 0 && time.GetElapsedTime(hits.Peek(), now) >= Window)
            {
                hits.Dequeue();
            }
            if (hits.Count >= settings.RateLimitPerMinute)
            {
                var remaining = (Window - time.GetElapsedTime(hits.Peek(), now)).TotalSeconds;
                return (false, Math.Max(1, (int)remaining + 1));
            }
            hits.Enqueue(now);
            return (true, 0);
        }
    }

    private void Sweep(long now)
    {
        foreach (var (ip, hits) in _hits.ToList())
        {
            if (hits.Count == 0 || time.GetElapsedTime(hits.Last(), now) >= Window)
            {
                _hits.Remove(ip);
            }
        }
        _lastSweep = now;
    }
}

/// <summary>
/// Her yanıta (hata, 413, 429 dahil) tarayıcı sertleştirme başlıkları; <c>/v1/</c> yanıtları önbelleğe alınmaz.
/// HSTS nginx'te verilir (TLS orada biter). Başlıklar yanıt başlarken eklenir: hata işleyicisi yanıtı
/// temizlese de kaybolmaz.
/// </summary>
public sealed class SecurityHeadersMiddleware(RequestDelegate next)
{
    public Task InvokeAsync(HttpContext context)
    {
        context.Response.OnStarting(() =>
        {
            var headers = context.Response.Headers;
            headers.XContentTypeOptions = "nosniff";
            headers.XFrameOptions = "DENY";
            headers["Referrer-Policy"] = "no-referrer";
            if (context.Request.Path.StartsWithSegments("/v1"))
            {
                headers.CacheControl = "no-store";
            }
            return Task.CompletedTask;
        });
        return next(context);
    }
}

internal static class Json
{
    public static async Task WriteAsync(HttpContext context, int status, string body)
    {
        context.Response.StatusCode = status;
        context.Response.ContentType = "application/json";
        await context.Response.WriteAsync(body);
    }
}
