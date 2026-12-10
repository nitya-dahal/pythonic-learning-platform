using System;
using System.Data.SqlClient;

namespace Pythonic
{

    public static class Seeder
    {
        public static void EnsureDefaultAccounts()
        {
            try
            {
                AddIfMissing("Site Administrator", "admin",      "admin@pythonic.local",      "Admin@123", "Admin");
                AddIfMissing("Demo Instructor",    "instructor", "instructor@pythonic.local", "Teach@123", "Instructor");
            }
            catch (Exception)
            {

            }
        }

        private static void AddIfMissing(string fullName, string username, string email, string password, string role)
        {
            int count = (int)Db.GetScalar(
                "SELECT COUNT(*) FROM Users WHERE Username = @u",
                new SqlParameter("@u", username));
            if (count > 0) return;

            Db.Execute(
                "INSERT INTO Users (FullName, Username, Email, PasswordHash, Role) VALUES (@n, @u, @e, @p, @r)",
                new SqlParameter("@n", fullName),
                new SqlParameter("@u", username),
                new SqlParameter("@e", email),
                new SqlParameter("@p", Security.HashPassword(password)),
                new SqlParameter("@r", role));
        }
    }
}
