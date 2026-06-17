FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY ["Warsha.API.Domain/Warsha.API.Domain.csproj", "Warsha.API.Domain/"]
COPY ["Warsha.API.Application/Warsha.API.Application.csproj", "Warsha.API.Application/"]
COPY ["Warsha.API.Infrastructure/Warsha.API.Infrastructure.csproj", "Warsha.API.Infrastructure/"]
COPY ["Warsha.API.API/Warsha.API.API.csproj", "Warsha.API.API/"]
RUN dotnet restore "Warsha.API.API/Warsha.API.API.csproj"
COPY . .
RUN dotnet publish "Warsha.API.API/Warsha.API.API.csproj" -c Release -o /app/publish

FROM base AS final
WORKDIR /app
COPY --from=build /app/publish .
ENV ASPNETCORE_URLS=http://+:8080
ENTRYPOINT ["dotnet", "Warsha.API.API.dll"]
