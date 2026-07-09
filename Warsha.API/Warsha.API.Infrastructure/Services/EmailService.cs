using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

public class EmailService : IEmailService
{
    private static readonly HttpClient HttpClient = new();

    public Task SendOtpAsync(string toEmail, string otpCode)
    {
        var body = $"""
            <div style='font-family: Arial, sans-serif; max-width: 400px; margin: 0 auto; padding: 20px;'>
                <h2 style='color: #333;'>Warsha</h2>
                <p>Your verification code is:</p>
                <div style='background: #f5f5f5; padding: 15px; text-align: center; font-size: 32px; font-weight: bold; letter-spacing: 8px; border-radius: 8px;'>
                    {otpCode}
                </div>
                <p style='color: #666; font-size: 14px; margin-top: 15px;'>This code expires in 5 minutes.</p>
                <p style='color: #999; font-size: 12px;'>If you did not request this code, please ignore this email.</p>
            </div>
            """;

        return SendEmailAsync(toEmail, "Warsha - Email Verification Code", body);
    }

    public async Task SendEmailAsync(string toEmail, string subject, string htmlBody)
    {
        var clientId = Environment.GetEnvironmentVariable("GMAIL_CLIENT_ID")
            ?? throw new InvalidOperationException("GMAIL_CLIENT_ID is not configured.");
        var clientSecret = Environment.GetEnvironmentVariable("GMAIL_CLIENT_SECRET")
            ?? throw new InvalidOperationException("GMAIL_CLIENT_SECRET is not configured.");
        var refreshToken = Environment.GetEnvironmentVariable("GMAIL_REFRESH_TOKEN")
            ?? throw new InvalidOperationException("GMAIL_REFRESH_TOKEN is not configured.");
        var senderEmail = Environment.GetEnvironmentVariable("GMAIL_SENDER_EMAIL")
            ?? throw new InvalidOperationException("GMAIL_SENDER_EMAIL is not configured.");
        var senderName = Environment.GetEnvironmentVariable("GMAIL_SENDER_NAME") ?? "Warsha";

        var accessToken = await GetAccessTokenAsync(clientId, clientSecret, refreshToken);

        var rawEmail = BuildMimeMessage(senderName, senderEmail, toEmail, subject, htmlBody);
        var base64Url = Convert.ToBase64String(Encoding.UTF8.GetBytes(rawEmail))
            .Replace('+', '-')
            .Replace('/', '_')
            .TrimEnd('=');

        var payload = JsonSerializer.Serialize(new { raw = base64Url });
        var request = new HttpRequestMessage(HttpMethod.Post,
            "https://gmail.googleapis.com/gmail/v1/users/me/messages/send")
        {
            Content = new StringContent(payload, Encoding.UTF8, "application/json")
        };
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);

        var response = await HttpClient.SendAsync(request);

        if (!response.IsSuccessStatusCode)
        {
            var errorBody = await response.Content.ReadAsStringAsync();
            throw new InvalidOperationException($"Gmail API error: {response.StatusCode} - {errorBody}");
        }
    }

    private static async Task<string> GetAccessTokenAsync(
        string clientId, string clientSecret, string refreshToken)
    {
        var tokenRequest = new FormUrlEncodedContent(new Dictionary<string, string>
        {
            ["client_id"] = clientId,
            ["client_secret"] = clientSecret,
            ["refresh_token"] = refreshToken,
            ["grant_type"] = "refresh_token"
        });

        var response = await HttpClient.PostAsync("https://oauth2.googleapis.com/token", tokenRequest);
        var json = await response.Content.ReadAsStringAsync();

        if (!response.IsSuccessStatusCode)
            throw new InvalidOperationException($"Failed to refresh Gmail token: {json}");

        using var doc = JsonDocument.Parse(json);
        return doc.RootElement.GetProperty("access_token").GetString()!;
    }

    private static string BuildMimeMessage(
        string senderName, string senderEmail, string toEmail, string subject, string htmlBody)
    {
        return $"""
            From: {senderName} <{senderEmail}>
            To: {toEmail}
            Subject: {subject}
            MIME-Version: 1.0
            Content-Type: text/html; charset=UTF-8

            {htmlBody}
            """;
    }
}
