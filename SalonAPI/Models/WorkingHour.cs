using System;
using System.Collections.Generic;

namespace SalonAPI.Models;

public partial class WorkingHour
{
    public int Id { get; set; }

    public int StaffId { get; set; }

    public int DayOfWeek { get; set; }

    public TimeOnly StartTime { get; set; }

    public TimeOnly EndTime { get; set; }

    public bool? IsWorkingDay { get; set; }

    public virtual Staff Staff { get; set; } = null!;
}
