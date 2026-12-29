using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace AppServiceSqlWebapp.Web.Data;

public sealed class DesignTimeLogisticsDbContextFactory : IDesignTimeDbContextFactory<LogisticsDbContext>
{
    public LogisticsDbContext CreateDbContext(string[] args)
    {
        var options = new DbContextOptionsBuilder<LogisticsDbContext>()
            .UseSqlServer("Server=localhost;Database=design-time;Integrated Security=true;TrustServerCertificate=true")
            .Options;
        return new LogisticsDbContext(options);
    }
}
