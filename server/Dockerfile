# Derleme aşaması
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY QrPro.Api/QrPro.Api.csproj QrPro.Api/
RUN dotnet restore QrPro.Api/QrPro.Api.csproj
COPY QrPro.Api/ QrPro.Api/
RUN dotnet publish QrPro.Api/QrPro.Api.csproj -c Release -o /app --no-restore -p:UseAppHost=false

# Çalışma aşaması: "chiseled" imaj (kabuk, paket yöneticisi ve gereksiz kütüphane yok; saldırı yüzeyi küçük).
# InvariantGlobalization açık olduğundan ICU gerekmez. Sağlık denetimi kabuk istemez (aynı ikili, exec biçimi).
FROM mcr.microsoft.com/dotnet/aspnet:10.0-noble-chiseled
WORKDIR /app
# Dosyalar root'a ait kalır: uygulama kullanıcısı kendi ikililerini değiştiremez.
COPY --from=build /app .

# Paylaşımlı sunucu: iş istasyonu GC'si daha az bellek tutar.
ENV ASPNETCORE_HTTP_PORTS=8080 \
    DOTNET_gcServer=0 \
    DOTNET_CLI_TELEMETRY_OPTOUT=1

# Ayrıcalıksız kullanıcı (uid/gid 10001; imajda passwd kaydı gerekmez). /secrets bağlaması bu kullanıcıya okunur
# olmalı (README). Dosya sistemi salt okunur olabilir (docker-compose.yml: read_only, /tmp tmpfs).
USER 10001:10001
EXPOSE 8080
# Konteyner yalnızca 127.0.0.1'e yayınlanır; gelen her bağlantı nginx'tendir, X-Forwarded-For güvenilir.
ENTRYPOINT ["dotnet", "QrPro.Api.dll"]
