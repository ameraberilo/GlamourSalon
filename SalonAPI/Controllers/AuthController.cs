using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using SalonAPI.Models;
using SalonAPI.Services;

namespace SalonAPI.Controllers;

[Route("api/[controller]/[action]")]
[ApiController]
public class AuthController : ControllerBase
{
    private readonly SalonContext _context;
    private readonly IConfiguration _config;
    private readonly EmailService _emailService;

    public AuthController(SalonContext context, IConfiguration config, EmailService emailService)
    {
        _context = context;
        _config = config;
        _emailService = emailService;
    }

    [HttpPost]
    public async Task<IActionResult> Register([FromBody] RegisterDto dto)
    {
        if (await _context.Users.AnyAsync(u => u.Email == dto.Email))
            return BadRequest("Email vec postoji.");

        var verificationToken = Guid.NewGuid().ToString();

        var user = new User
        {
            FirstName = dto.FirstName,
            LastName = dto.LastName,
            Email = dto.Email,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.Password),
            RoleId = dto.RoleId == 1 ? 1 : 2,
            IsEmailVerified = false,
            TwoFactorCode = verificationToken,
            TwoFactorExpiry = DateTime.Now.AddHours(24)
        };

        _context.Users.Add(user);
        await _context.SaveChangesAsync();
        await _emailService.SendVerificationEmailAsync(dto.Email, verificationToken);

        return Ok("Registracija uspjesna. Provjerite email za verifikaciju.");
    }

    [HttpGet]
    public async Task<IActionResult> VerifyEmail([FromQuery] string token)
    {
        var user = await _context.Users.FirstOrDefaultAsync(u => u.TwoFactorCode == token);
        if (user == null) return BadRequest("Nevazeci token.");

        user.IsEmailVerified = true;
        user.TwoFactorCode = null;
        user.TwoFactorExpiry = null;
        await _context.SaveChangesAsync();

        return Ok("Email verifikovan uspjesno.");
    }

    [HttpPost]
    public async Task<IActionResult> Login([FromBody] LoginDto dto)
    {
        var user = await _context.Users.Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Email == dto.Email);

        if (user == null || !BCrypt.Net.BCrypt.Verify(dto.Password, user.PasswordHash))
            return Unauthorized("Pogresni podaci.");

        if (user.IsEmailVerified == false)
            return BadRequest("Email nije verifikovan.");

        var code = new Random().Next(100000, 999999).ToString();
        user.TwoFactorCode = code;
        user.TwoFactorExpiry = DateTime.Now.AddMinutes(10);
        await _context.SaveChangesAsync();

        await _emailService.SendTwoFactorCodeAsync(dto.Email, code);

        return Ok(new { message = "2FA kod poslan na email.", userId = user.Id });
    }

    [HttpPost]
    public async Task<IActionResult> VerifyTwoFactor([FromBody] TwoFactorDto dto)
    {
        var user = await _context.Users.Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Id == dto.UserId);

        if (user == null) return NotFound();

        if (user.TwoFactorCode != dto.Code || user.TwoFactorExpiry < DateTime.Now)
            return BadRequest("Nevazeci ili istekli kod.");

        user.TwoFactorCode = null;
        user.TwoFactorExpiry = null;
        await _context.SaveChangesAsync();

        var token = GenerateJwtToken(user);
        return Ok(new { token, role = user.Role!.Name, userId = user.Id });
    }
    [HttpGet]
    [Microsoft.AspNetCore.Authorization.Authorize]
    public async Task<IActionResult> GetMe()
    {
        var userIdStr = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (userIdStr == null) return Unauthorized();

        var userId = int.Parse(userIdStr);
        var user = await _context.Users
            .Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Id == userId);

        if (user == null) return NotFound();

        var appointmentsCount = await _context.Appointments
            .CountAsync(a => a.UserId == userId);

        return Ok(new
        {
            id = user.Id,
            firstName = user.FirstName,
            lastName = user.LastName,
            email = user.Email,
            role = user.Role!.Name,
            createdAt = user.CreatedAt,
            appointmentsCount = appointmentsCount
        });
    }

    private string GenerateJwtToken(User user)
    {
        var claims = new[]
        {
            new Claim(ClaimTypes.NameIdentifier, user.Id.ToString()),
            new Claim(ClaimTypes.Email, user.Email),
            new Claim(ClaimTypes.Role, user.Role!.Name)
        };

        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_config["Jwt:Key"]!));
        var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var token = new JwtSecurityToken(
            issuer: _config["Jwt:Issuer"],
            audience: _config["Jwt:Audience"],
            claims: claims,
            expires: DateTime.Now.AddDays(1),
            signingCredentials: creds);

        return new JwtSecurityTokenHandler().WriteToken(token);
    }
}

public class RegisterDto
{
    public string FirstName { get; set; } = "";
    public string LastName { get; set; } = "";
    public string Email { get; set; } = "";
    public string Password { get; set; } = "";
    public int RoleId { get; set; } = 2;
}

public class LoginDto
{
    public string Email { get; set; } = "";
    public string Password { get; set; } = "";
}

public class TwoFactorDto
{
    public int UserId { get; set; }
    public string Code { get; set; } = "";
}
