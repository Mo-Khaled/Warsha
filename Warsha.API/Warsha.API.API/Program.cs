using System.Text.Json;
using System.Net;
using System.Security.Claims;
using System.Text;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using StackExchange.Redis;
using Warsha.API.API.Hubs;
using Warsha.API.API.Middleware;
using Warsha.API.API.Services;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Interfaces;
using Warsha.API.Infrastructure.Data;
using Warsha.API.Infrastructure.Repositories;
using Warsha.API.Infrastructure.Services;

var builder = WebApplication.CreateBuilder(args);

builder.WebHost.ConfigureKestrel(options =>
{
    options.Limits.MaxRequestBodySize = 10 * 1024 * 1024; // 10 MB
});

var enableSwagger = builder.Environment.IsDevelopment()
    || Environment.GetEnvironmentVariable("ENABLE_SWAGGER") == "true";

builder.Services.AddControllers();
builder.Services.AddSignalR()
    .AddJsonProtocol(options =>
    {
        options.PayloadSerializerOptions.PropertyNamingPolicy = JsonNamingPolicy.CamelCase;
    });
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options =>
{
    options.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "Warsha API",
        Version = "v1",
        Description = "Vehicle service management and workshop marketplace platform"
    });

    options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Name = "Authorization",
        Type = SecuritySchemeType.Http,
        Scheme = "bearer",
        BearerFormat = "JWT",
        In = ParameterLocation.Header,
        Description = "Enter your JWT token"
    });

    options.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference
                {
                    Type = ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });
});

var databaseUrl = Environment.GetEnvironmentVariable("DATABASE_URL");
string connectionString;

if (!string.IsNullOrEmpty(databaseUrl) && databaseUrl.StartsWith("postgresql://"))
{
    var uri = new Uri(databaseUrl);
    var userInfo = uri.UserInfo.Split(':');
    connectionString = $"Host={uri.Host};Port={uri.Port};Database={uri.AbsolutePath.TrimStart('/')};Username={userInfo[0]};Password={userInfo[1]};SSL Mode=Prefer;Trust Server Certificate=true";
}
else
{
    connectionString = databaseUrl ?? builder.Configuration.GetConnectionString("DefaultConnection")!;
}

builder.Services.AddDbContext<WarshaDbContext>(options =>
    options.UseNpgsql(connectionString));

var jwtKey = Environment.GetEnvironmentVariable("JWT_KEY") ?? builder.Configuration["Jwt:Key"]!;
var jwtIssuer = Environment.GetEnvironmentVariable("JWT_ISSUER") ?? builder.Configuration["Jwt:Issuer"]!;
var jwtAudience = Environment.GetEnvironmentVariable("JWT_AUDIENCE") ?? builder.Configuration["Jwt:Audience"]!;

// Guard: prevent deploying with the well-known placeholder key
const string JwtPlaceholderKey = "YourSuperSecretKeyThatIsAtLeast32Characters!";
if (!builder.Environment.IsDevelopment() && jwtKey == JwtPlaceholderKey)
    throw new InvalidOperationException(
        "JWT_KEY must be set to a secure secret via the JWT_KEY environment variable before running in non-Development environments.");

builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ValidIssuer = jwtIssuer,
            ValidAudience = jwtAudience,
            IssuerSigningKey = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(jwtKey))
        };
    });

builder.Services.AddAuthorization();
builder.Services.AddHttpContextAccessor();
builder.Services.Configure<ForwardedHeadersOptions>(options =>
{
    options.ForwardedHeaders = ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto;
    options.KnownNetworks.Clear();
    options.KnownProxies.Clear();
});

builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = 429;

    // Global baseline: 200 req/min per IP — protects anonymous endpoints
    options.GlobalLimiter = PartitionedRateLimiter.Create<HttpContext, IPAddress>(ctx =>
    {
        var ip = ctx.Connection.RemoteIpAddress ?? IPAddress.Loopback;
        return RateLimitPartition.GetFixedWindowLimiter(ip, _ => new FixedWindowRateLimiterOptions
        {
            PermitLimit = 200,
            Window = TimeSpan.FromMinutes(1),
        });
    });

    options.AddFixedWindowLimiter("auth", limiter =>
    {
        limiter.PermitLimit = 10;
        limiter.Window = TimeSpan.FromMinutes(1);
        limiter.QueueLimit = 0;
    });

    options.AddFixedWindowLimiter("otp", limiter =>
    {
        limiter.PermitLimit = 5;
        limiter.Window = TimeSpan.FromMinutes(5);
        limiter.QueueLimit = 0;
    });

    options.AddFixedWindowLimiter("general", limiter =>
    {
        limiter.PermitLimit = 100;
        limiter.Window = TimeSpan.FromMinutes(1);
        limiter.QueueLimit = 0;
    });

    // AI requests are expensive (external provider cost per call), so this
    // gets its own tighter, per-user (not per-IP) budget on top of the daily
    // quota — the daily cap controls total cost, this controls burst abuse
    // from a single account.
    options.AddPolicy("ai-ask", httpContext =>
    {
        var userId = httpContext.User.FindFirstValue("user_id")
            ?? httpContext.Connection.RemoteIpAddress?.ToString()
            ?? "unknown";
        return RateLimitPartition.GetFixedWindowLimiter(userId, _ => new FixedWindowRateLimiterOptions
        {
            PermitLimit = 8,
            Window = TimeSpan.FromMinutes(1),
            QueueLimit = 0,
        });
    });
});

builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
    {
        var configuredOrigins = Environment.GetEnvironmentVariable("ALLOWED_ORIGINS")?.Split(',', StringSplitOptions.TrimEntries | StringSplitOptions.RemoveEmptyEntries);
        if (builder.Environment.IsDevelopment())
        {
            policy.SetIsOriginAllowed(IsLoopbackDevelopmentOrigin);
        }
        else
        {
            policy.WithOrigins(configuredOrigins ?? new[] { "http://localhost:3000", "http://localhost:8080", "http://localhost:5173" });
        }

        policy.AllowAnyHeader()
            .AllowAnyMethod()
            .AllowCredentials()
            .WithExposedHeaders("X-Total-Count");
    });
});

static bool IsLoopbackDevelopmentOrigin(string origin)
{
    return Uri.TryCreate(origin, UriKind.Absolute, out var uri)
        && uri.Scheme == Uri.UriSchemeHttp
        && (uri.Host.Equals("localhost", StringComparison.OrdinalIgnoreCase)
            || uri.Host.Equals("127.0.0.1", StringComparison.Ordinal));
}

var rawRedisUrl = Environment.GetEnvironmentVariable("REDIS_URL")
    ?? builder.Configuration["Redis:ConnectionString"]
    ?? "localhost:6379";
var redisConnectionString = rawRedisUrl;
if (rawRedisUrl.StartsWith("redis://") || rawRedisUrl.StartsWith("rediss://"))
{
    var uri = new Uri(rawRedisUrl);
    var password = uri.UserInfo.Contains(':') ? uri.UserInfo.Split(':')[1] : uri.UserInfo;
    redisConnectionString = $"{uri.Host}:{uri.Port},password={password},abortConnect=false,ssl={rawRedisUrl.StartsWith("rediss://")}";
}
var redisInstanceName = builder.Configuration["Redis:InstanceName"] ?? "Warsha:";

builder.Services.AddStackExchangeRedisCache(options =>
{
    options.Configuration = redisConnectionString;
    options.InstanceName = redisInstanceName;
});
builder.Services.AddSingleton<IConnectionMultiplexer>(sp =>
{
    var logger = sp.GetRequiredService<ILogger<Program>>();
    try
    {
        return ConnectionMultiplexer.Connect(redisConnectionString);
    }
    catch (Exception ex)
    {
        logger.LogError(ex, "Failed to connect to Redis at startup, retrying with abortConnect=false");
        var config = ConfigurationOptions.Parse(redisConnectionString);
        config.AbortOnConnectFail = false;
        return ConnectionMultiplexer.Connect(config);
    }
});
builder.Services.AddSingleton<ICacheService, RedisCacheService>();

builder.Services.AddHealthChecks()
    .AddRedis(redisConnectionString, name: "redis", tags: new[] { "ready" });

builder.Services.AddScoped(typeof(IRepository<>), typeof(Repository<>));
builder.Services.AddScoped<IUnitOfWork, UnitOfWork>();
builder.Services.AddScoped<IJwtService, JwtService>();
builder.Services.AddScoped<IEmailService, EmailService>();
builder.Services.AddScoped<IAiService, OpenRouterService>();
builder.Services.AddSingleton<ILocalIntentService, LocalIntentService>();
builder.Services.AddScoped<IAuthService, AuthService>();
builder.Services.AddScoped<ICurrentUserService, CurrentUserService>();
builder.Services.AddScoped<ICustomerVehicleBrandService, CustomerVehicleBrandService>();
builder.Services.AddScoped<IVehiclePhotoService, VehiclePhotoService>();
builder.Services.AddScoped<IUserProfilePhotoService, UserProfilePhotoService>();
builder.Services.AddScoped<ILookupChangeNotifier, SignalRLookupChangeNotifier>();
builder.Services.AddScoped<IStorageService, RailwayS3StorageService>();
builder.Services.AddScoped<Warsha.API.Infrastructure.Services.IAuditService, Warsha.API.Infrastructure.Services.AuditService>();

// Payment & Subscription — native in-app purchases, verified server-side
// against Apple/Google directly (see Services/Iap/).
builder.Services.AddHttpClient("AppleIAP");
builder.Services.AddScoped<Warsha.API.Application.Interfaces.IIapVerificationService, Warsha.API.Infrastructure.Services.Iap.AppleIapService>();
builder.Services.AddScoped<Warsha.API.Application.Interfaces.IIapVerificationService, Warsha.API.Infrastructure.Services.Iap.GoogleIapService>();
builder.Services.AddScoped<Warsha.API.Infrastructure.Services.Iap.IapVerificationServiceFactory>();
builder.Services.AddScoped<Warsha.API.Application.Interfaces.ISubscriptionService, Warsha.API.Infrastructure.Services.SubscriptionService>();
builder.Services.AddScoped<Warsha.API.Application.Interfaces.IFeatureGateService, Warsha.API.Infrastructure.Services.FeatureGateService>();
builder.Services.AddHostedService<Warsha.API.Infrastructure.Services.SubscriptionBackgroundService>();

var app = builder.Build();

if (enableSwagger)
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<WarshaDbContext>();
    db.Database.Migrate();

    // Lookup data (brands, colors, etc.) is cached for hours - a migration
    // that changes it (seeded brands, backfilled hex values) would otherwise
    // sit stale in the cache until it expires. Clearing it on every startup
    // keeps it in sync with whatever the migration just applied.
    var cache = scope.ServiceProvider.GetRequiredService<ICacheService>();
    await cache.RemoveByPrefixAsync("lookup:");

    await Warsha.API.Infrastructure.Data.Seed.AdminBootstrapper.EnsureAdminExistsAsync(db, app.Environment.IsDevelopment());
    if (app.Environment.IsDevelopment())
        await Warsha.API.Infrastructure.Data.Seed.DemoDataSeeder.SeedAsync(db);
}

app.UseForwardedHeaders();
app.UseMiddleware<Warsha.API.API.Middleware.SecurityHeadersMiddleware>();
app.UseMiddleware<ExceptionHandlingMiddleware>();
app.UseMiddleware<IdempotencyMiddleware>();
app.UseHttpsRedirection();
app.UseCors();
app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();
app.UseMiddleware<Warsha.API.API.Middleware.TenantMiddleware>();
app.MapControllers();
app.MapHub<LookupHub>("/hubs/lookups");
app.MapHealthChecks("/health", new HealthCheckOptions
{
    Predicate = check => check.Tags.Contains("ready")
});

app.Run();
