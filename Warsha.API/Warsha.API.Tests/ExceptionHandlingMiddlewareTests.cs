using System.Net;
using System.Text.Json;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Warsha.API.API.Middleware;
using Warsha.API.Application.Exceptions;

namespace Warsha.API.Tests;

public class ExceptionHandlingMiddlewareTests
{
    [Fact]
    public async Task ApiException_ReturnsStructuredConflictResponse()
    {
        using var host = await new HostBuilder()
            .ConfigureWebHost(webBuilder =>
            {
                webBuilder.UseTestServer();
                webBuilder.ConfigureServices(services => services.AddLogging(b => b.AddConsole()));
                webBuilder.Configure(app =>
                {
                    app.UseMiddleware<ExceptionHandlingMiddleware>();
                    app.Run(_ => throw new ApiException(
                        StatusCodes.Status409Conflict,
                        ApiErrorCodes.PhoneAlreadyExists,
                        "This phone number is already associated with an existing account."));
                });
            })
            .StartAsync();

        var response = await host.GetTestClient().PostAsync("/api/auth/register", null);
        var body = await response.Content.ReadAsStringAsync();
        using var json = JsonDocument.Parse(body);

        Assert.Equal(HttpStatusCode.Conflict, response.StatusCode);
        Assert.Equal(ApiErrorCodes.PhoneAlreadyExists, json.RootElement.GetProperty("code").GetString());
        Assert.Equal(
            "This phone number is already associated with an existing account.",
            json.RootElement.GetProperty("message").GetString());
    }
}
