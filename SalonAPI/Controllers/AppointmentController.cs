using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SalonAPI.Models;
using SalonAPI.Services;
using System.Security.Claims;

namespace SalonAPI.Controllers;

[Route("api/[controller]/[action]")]
[ApiController]
public class AppointmentsController : ControllerBase
{
    private readonly SalonContext _context;
    private readonly AiRecommendationService _aiService;

    public AppointmentsController(SalonContext context, AiRecommendationService aiService)
    {
        _context = context;
        _aiService = aiService;
    }

    [HttpGet]
    [Authorize]
    public async Task<IActionResult> GetMyAppointments()
    {
        var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
        var appointments = await _context.Appointments
            .Include(a => a.Service)
            .Include(a => a.Staff)
            .Where(a => a.UserId == userId)
            .OrderByDescending(a => a.AppointmentDate)
            .ToListAsync();

        return Ok(appointments);
    }

    [HttpGet]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> GetAll()
    {
        var appointments = await _context.Appointments
            .Include(a => a.Service)
            .Include(a => a.Staff)
            .Include(a => a.User)
            .OrderByDescending(a => a.AppointmentDate)
            .ToListAsync();

        return Ok(appointments);
    }

    [HttpPost]
    [Authorize]
    public async Task<IActionResult> CreateAppointment([FromBody] CreateAppointmentDto dto)
    {
        var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

        var conflict = await _context.Appointments.AnyAsync(a =>
            a.StaffId == dto.StaffId &&
            a.AppointmentDate == dto.AppointmentDate &&
            a.Status != "Cancelled");

        if (conflict) return BadRequest("Termin je vec zauzet.");

        var appointment = new Appointment
        {
            UserId = userId,
            StaffId = dto.StaffId,
            ServiceId = dto.ServiceId,
            AppointmentDate = dto.AppointmentDate,
            Notes = dto.Notes,
            Status = "Pending"
        };

        _context.Appointments.Add(appointment);
        await _context.SaveChangesAsync();

        return Ok(new { message = "Termin uspjesno kreiran.", id = appointment.Id });
    }

    [HttpPut("{id}")]
    [Authorize]
    public async Task<IActionResult> CancelAppointment(int id)
    {
        var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
        var role = User.FindFirstValue(ClaimTypes.Role);

        var appointment = await _context.Appointments.FindAsync(id);
        if (appointment == null) return NotFound();

        if (appointment.UserId != userId && role != "Admin")
            return Forbid();

        appointment.Status = "Cancelled";
        await _context.SaveChangesAsync();

        return Ok("Termin otkazan.");
    }

    [HttpPut("{id}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> UpdateStatus(int id, [FromBody] string status)
    {
        var appointment = await _context.Appointments.FindAsync(id);
        if (appointment == null) return NotFound();

        appointment.Status = status;
        await _context.SaveChangesAsync();

        return Ok("Status azuriran.");
    }

    [HttpGet]
    [Authorize]
    public async Task<IActionResult> GetAvailableSlots([FromQuery] int staffId, [FromQuery] int serviceId, [FromQuery] DateTime date)
    {
        var slots = await _aiService.GetAvailableTimeSlotsAsync(staffId, serviceId, date);
        return Ok(slots);
    }

    [HttpGet]
    [Authorize]
    public async Task<IActionResult> GetRecommendedServices()
    {
        var userId = int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
        var services = await _aiService.GetRecommendedServicesAsync(userId);
        return Ok(services);
    }

    [HttpGet]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> GetBusiestHours()
    {
        var result = await _aiService.GetBusiestHoursAnalysisAsync();
        return Ok(result);
    }
}

public class CreateAppointmentDto
{
    public int StaffId { get; set; }
    public int ServiceId { get; set; }
    public DateTime AppointmentDate { get; set; }
    public string? Notes { get; set; }
}
