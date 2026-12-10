using System;
using System.Security.Cryptography;

namespace Pythonic
{

    public static class Security
    {
        private const int Iterations = 100000;
        private const int SaltSize   = 16;
        private const int HashSize   = 32;

        public static string HashPassword(string password)
        {
            byte[] salt = new byte[SaltSize];
            using (RNGCryptoServiceProvider rng = new RNGCryptoServiceProvider())
            {
                rng.GetBytes(salt);
            }
            byte[] hash = Pbkdf2(password, salt, Iterations);
            return Iterations + "." + Convert.ToBase64String(salt) + "." + Convert.ToBase64String(hash);
        }

        public static bool VerifyPassword(string password, string stored)
        {
            string[] parts = stored.Split('.');
            if (parts.Length != 3) return false;

            int iterations;
            if (!int.TryParse(parts[0], out iterations)) return false;

            byte[] salt     = Convert.FromBase64String(parts[1]);
            byte[] expected = Convert.FromBase64String(parts[2]);
            byte[] actual   = Pbkdf2(password, salt, iterations);

            int diff = expected.Length ^ actual.Length;
            for (int i = 0; i < expected.Length && i < actual.Length; i++)
            {
                diff |= expected[i] ^ actual[i];
            }
            return diff == 0;
        }

        private static byte[] Pbkdf2(string password, byte[] salt, int iterations)
        {
            using (Rfc2898DeriveBytes kdf = new Rfc2898DeriveBytes(password, salt, iterations, HashAlgorithmName.SHA256))
            {
                return kdf.GetBytes(HashSize);
            }
        }

        public static int MinPasswordLength()
        {
            try
            {
                object value = Db.GetScalar("SELECT SettingValue FROM Settings WHERE SettingKey = 'MinPasswordLength'");
                int n;
                if (value != null && int.TryParse(value.ToString(), out n) && n >= 6) return n;
            }
            catch (Exception)
            {

            }
            return 8;
        }

        public static bool IsPasswordStrong(string password)
        {
            if (string.IsNullOrEmpty(password) || password.Length < MinPasswordLength()) return false;

            bool hasLetter = false, hasDigit = false;
            foreach (char c in password)
            {
                if (char.IsLetter(c)) hasLetter = true;
                if (char.IsDigit(c))  hasDigit = true;
            }
            return hasLetter && hasDigit;
        }

        public static string NewToken()
        {
            byte[] bytes = new byte[32];
            using (RNGCryptoServiceProvider rng = new RNGCryptoServiceProvider())
            {
                rng.GetBytes(bytes);
            }

            return Convert.ToBase64String(bytes).Replace('+', '-').Replace('/', '_').TrimEnd('=');
        }

        public static string DashboardUrl(string role)
        {
            return "~/" + role + "/Dashboard.aspx";
        }
    }
}
