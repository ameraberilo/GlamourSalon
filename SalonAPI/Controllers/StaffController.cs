using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SalonAPI.Models;

namespace SalonAPI.Controllers;

[Route("api/[controller]/[action]")]
[ApiController]
public class StaffController : ControllerBase
{
    private readonly SalonContext _context;

    public StaffController(SalonContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<IActionResult> GetAll()
    {
        var staff = await _context.Staff
            .Where(s => s.IsActive == true)
            .Include(s => s.StaffServices)
            .ThenInclude(ss => ss.Service)
            .ToListAsync();
        return Ok(staff);
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(int id)
    {
        var staff = await _context.Staff
            .Include(s => s.StaffServices)
            .ThenInclude(ss => ss.Service)
            .FirstOrDefaultAsync(s => s.Id == id);

        if (staff == null) return NotFound();
        return Ok(staff);
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Create([FromBody] StaffDto dto)
    {
        var staff = new Staff
        {
            FirstName = dto.FirstName,
            LastName = dto.LastName,
            Email = dto.Email,
            PhoneNumber = dto.PhoneNumber,
            Bio = dto.Bio,
            IsActive = true
        };

        _context.Staff.Add(staff);
        await _context.SaveChangesAsync();
        return Ok(staff);
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Delete(int id)
    {
        var staff = await _context.Staff.FindAsync(id);
        if (staff == null) return NotFound();

        staff.IsActive = false;
        await _context.SaveChangesAsync();
        return Ok("Radnik deaktiviran.");
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> AssignService([FromBody] AssignServiceDto dto)
    {
        var exists = await _context.StaffServices
            .AnyAsync(ss => ss.StaffId == dto.StaffId && ss.ServiceId == dto.ServiceId);

        if (exists) return BadRequest("Vec dodijeljeno.");

        _context.StaffServices.Add(new StaffService
        {
            StaffId = dto.StaffId,
            ServiceId = dto.ServiceId
        });

        await _context.SaveChangesAsync();
        return Ok("Usluga dodijeljena radniku.");
    }
}

public class StaffDto
{
    public string FirstName { get; set; } = "";
    public string LastName { get; set; } = "";
    public string? Email { get; set; }
    public string? PhoneNumber { get; set; }
    public string? Bio { get; set; }
}

public class AssignServiceDto
{
    public int StaffId { get; set; }
    public int ServiceId { get; set; }
}
