using System.Net;
using System.Text.Json;
using Warsha.API.Application.Exceptions;

namespace Warsha.API.API.Middleware;

public class ExceptionHandlingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<ExceptionHandlingMiddleware> _logger;
    private readonly IHostEnvironment _env;

    public ExceptionHandlingMiddleware(RequestDelegate next, ILogger<ExceptionHandlingMiddleware> logger, IHostEnvironment env)
    {
        _next = next;
        _logger = logger;
        _env = env;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await _next(context);
        }
        catch (Exception ex)
        {
            await HandleExceptionAsync(context, ex);
        }
    }

    private async Task HandleExceptionAsync(HttpContext context, Exception exception)
    {
        var (statusCode, code, message) = exception switch
        {
            ApiException apiException => ((HttpStatusCode)apiException.StatusCode, apiException.Code, apiException.Message),
            InvalidOperationException => (HttpStatusCode.BadRequest, "BAD_REQUEST", exception.Message),
            UnauthorizedAccessException => (HttpStatusCode.Forbidden, "FORBIDDEN", "Access denied."),
            KeyNotFoundException => (HttpStatusCode.NotFound, "NOT_FOUND", "Resource not found."),
            _ => (HttpStatusCode.InternalServerError, "UNEXPECTED_ERROR",
                _env.IsDevelopment() ? exception.Message : "An unexpected error occurred.")
        };

        _logger.LogError(exception, "Exception {StatusCode}: {Path}", (int)statusCode, context.Request.Path);

        context.Response.ContentType = "application/json";
        context.Response.StatusCode = (int)statusCode;

        var response = JsonSerializer.Serialize(new { code, message });
        await context.Response.WriteAsync(response);
    }
}
