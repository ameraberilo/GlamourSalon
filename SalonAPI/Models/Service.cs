using System;
using System.Collections.Generic;

namespace SalonAPI.Models;

public partial class Service
{
    public int Id { get; set; }

    public string Name { get; set; } = null!;

    public string? Description { get; set; }

    public int DurationMinutes { get; set; }

    public decimal Price { get; set; }

    public bool? IsActive { get; set; }

    public string? Category { get; set; }

    public virtual ICollection<Appointment> Appointments { get; set; } = new List<Appointment>();

    public virtual ICollection<StaffService> StaffServices { get; set; } = new List<StaffService>();
}
