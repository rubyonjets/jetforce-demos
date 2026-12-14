FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build

WORKDIR /src
COPY JetforceDemo.csproj ./
RUN dotnet restore
COPY Program.cs ./
RUN dotnet publish --configuration Release --no-restore --output /out

FROM mcr.microsoft.com/dotnet/aspnet:10.0

WORKDIR /app
COPY --from=build /out ./
ENV ASPNETCORE_HTTP_PORTS=8080

ENTRYPOINT ["dotnet", "JetforceDemo.dll"]
