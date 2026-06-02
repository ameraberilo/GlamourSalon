using System;
using System.Collections.Generic;

namespace SalonAPI.Models;

public partial class StaffService
{
    public int Id { get; set; }

    public int StaffId { get; set; }

    public int ServiceId { get; set; }

    public virtual Service Service { get; set; } = null!;

    public virtual Staff Staff { get; set; } = null!;
}
