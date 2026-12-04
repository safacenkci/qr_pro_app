using System.Net;
using System.Text;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Logging.Abstractions;
using QrPro.Api.Guards;
using QrPro.Api.Play;
using static QrPro.Api.Tests.Consts;

namespace QrPro.Api.Tests;

/// <summary>Girdi ayrıştırma, istemci IP'si ve beklenmeyen hatalar (veritabanı gerekmez).</summary>
public sealed class SecurityTests
{
    private static string? ErrorType(string json)
    {
        var (req, errors) = VerifyRequest.Parse(Encoding.UTF8.GetBytes(json));
        return req is null ? errors!["detail"]![0]!["type"]!.GetValue<string>() : null;
    }

    [Fact]
    public void DuplicateFieldsRejected()
    {
        Assert.Equal("json_invalid", ErrorType(
            $$"""{"packageName":"{{Pkg}}","productId":"{{Product}}","purchaseToken":"a","purchaseToken":"b"}"""));
        Assert.Null(ErrorType($$"""{"packageName":"{{Pkg}}","productId":"{{Product}}","purchaseToken":"a"}"""));
    }

    [Fact]
    public void MalformedBodiesDoNotThrow()
    {
        // Geçersiz UTF-8 baytı: 422 json_invalid (eskiden alan okunurken InvalidOperationException -> 500).
        byte[] badUtf8 =
        [
            .. Encoding.UTF8.GetBytes($$"""{"packageName":"{{Pkg}}","productId":"{{Product}}","purchaseToken":"a"""),
            0xFF, .. "\"}"u8,
        ];
        var (req, errors) = VerifyRequest.Parse(badUtf8);
        Assert.Null(req);
        Assert.Equal("json_invalid", errors!["detail"]![0]!["type"]!.GetValue<string>());

        // Çok derin iç içe yapı.
        var deep = new string('[', 200) + new string(']', 200);
        Assert.Equal("json_invalid", ErrorType($$"""{"packageName":{{deep}}}"""));

        // Eşi olmayan vekil karakter kaçışı: 422 (eskiden alan okunurken InvalidOperationException -> 500).
        Assert.Equal("string_unicode",
            ErrorType($$"""{"packageName":"{{Pkg}}","productId":"{{Product}}","purchaseToken":"\ud800"}"""));
        // Geçerli vekil çifti (emoji) sorunsuz.
        Assert.Null(ErrorType($$"""{"packageName":"{{Pkg}}","productId":"{{Product}}","purchaseToken":"😀"}"""));
    }

    private static string Resolve(string? forwardedFor = null, string? realIp = null, IPAddress? remote = null)
    {
        var context = new DefaultHttpContext();
        if (forwardedFor is not null)
        {
            context.Request.Headers["X-Forwarded-For"] = forwardedFor;
        }
        if (realIp is not null)
        {
            context.Request.Headers["X-Real-IP"] = realIp;
        }
        context.Connection.RemoteIpAddress = remote;
        return ClientIp.Resolve(context);
    }

    [Fact]
    public void ClientIpUsesLastForwardedEntry()
    {
        // nginx $proxy_add_x_forwarded_for: istemcinin uydurduğu girdiler başta, gerçek adres sonda.
        Assert.Equal("198.51.100.7", Resolve("203.0.113.9, 10.0.0.1,198.51.100.7"));
        Assert.Equal("198.51.100.7", Resolve("198.51.100.7"));
        Assert.Equal("198.51.100.7", Resolve("198.51.100.7:5678"));
        Assert.Equal("2001:db8::1", Resolve("[2001:db8::1]:443"));
        Assert.Equal("198.51.100.7", Resolve("::ffff:198.51.100.7"));
        // Çözülemeyen değer: X-Real-IP'ye, o da yoksa bağlantı adresine düşülür.
        Assert.Equal("192.0.2.1", Resolve("çöp", "192.0.2.1"));
        Assert.Equal("192.0.2.1", Resolve(new string('1', 5000), "192.0.2.1"));
        Assert.Equal("127.0.0.1", Resolve("x", "y", IPAddress.Loopback));
        Assert.Equal("unknown", Resolve());
    }

    [Fact]
    public void RateLimitKeyGroupsIpv6By64()
    {
        Assert.Equal("198.51.100.7", ClientIp.RateLimitKey("198.51.100.7"));
        Assert.Equal("2001:db8:1:2::/64", ClientIp.RateLimitKey("2001:db8:1:2:aaaa:bbbb:cccc:dddd"));
        Assert.Equal(ClientIp.RateLimitKey("2001:db8:1:2::1"), ClientIp.RateLimitKey("2001:db8:1:2::ffff"));
        Assert.NotEqual(ClientIp.RateLimitKey("2001:db8:1:2::1"), ClientIp.RateLimitKey("2001:db8:1:3::1"));
        Assert.Equal("unknown", ClientIp.RateLimitKey("unknown"));
    }

    [Fact]
    public async Task UnexpectedPublisherErrorIsUnverified()
    {
        var verifier = new PlayVerifier(
            new FakeSource(new FakePublisher(getException: new InvalidOperationException("https://x/tokens/gizli"))),
            NullLogger<PlayVerifier>.Instance);
        var r = await verifier.VerifyAsync(Pkg, Product, "gizli");
        Assert.Equal(((bool?)null, "unverified", "google_error"), (r.Valid, r.Status, r.Reason));
    }
}
