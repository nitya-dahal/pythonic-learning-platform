using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Web;

namespace Pythonic
{

    public static class Avatar
    {
        public const int MaxBytes = 2 * 1024 * 1024;
        public const int PresetCount = 8;

        private static string FolderPath()
        {
            return HttpContext.Current.Server.MapPath("~/Uploads/avatars");
        }

        private static string FilePath(int userId)
        {
            return Path.Combine(FolderPath(), "u" + userId + ".png");
        }

        public static string Url(int userId)
        {
            string file = FilePath(userId);
            if (File.Exists(file))
                return VirtualPathUtility.ToAbsolute("~/Uploads/avatars/u" + userId + ".png") + "?v=" + File.GetLastWriteTimeUtc(file).Ticks;
            return VirtualPathUtility.ToAbsolute("~/Images/avatars/default.png");
        }

        public static string Img(object userId, string cssClass)
        {
            int id;
            if (userId == null || !int.TryParse(Convert.ToString(userId), out id)) id = 0;
            return "<img class=\"avatar " + cssClass + "\" src=\"" + Url(id) + "\" alt=\"\" />";
        }

        public static string SaveUpload(int userId, HttpPostedFile file)
        {
            if (file == null || file.ContentLength == 0) return "Please choose a picture first.";
            if (file.ContentLength > MaxBytes) return "That picture is too big. The limit is 2 MB.";

            string ext = Path.GetExtension(file.FileName ?? "").ToLowerInvariant();
            if (ext != ".jpg" && ext != ".jpeg" && ext != ".png") return "Only JPG and PNG pictures are allowed.";

            byte[] data = new byte[file.ContentLength];
            int read = 0;
            while (read < data.Length)
            {
                int n = file.InputStream.Read(data, read, data.Length - read);
                if (n <= 0) break;
                read += n;
            }

            bool isPng = data.Length > 8 && data[0] == 0x89 && data[1] == 0x50 && data[2] == 0x4E && data[3] == 0x47;
            bool isJpg = data.Length > 3 && data[0] == 0xFF && data[1] == 0xD8 && data[2] == 0xFF;
            if (!isPng && !isJpg) return "That file is not a real JPG or PNG picture.";

            try
            {
                using (MemoryStream ms = new MemoryStream(data))
                using (Image source = Image.FromStream(ms))
                {
                    if (source.Width > 6000 || source.Height > 6000) return "That picture is too large (maximum 6000 pixels wide or high).";

                    int side = Math.Min(source.Width, source.Height);
                    Rectangle crop = new Rectangle((source.Width - side) / 2, (source.Height - side) / 2, side, side);

                    using (Bitmap result = new Bitmap(256, 256))
                    using (Graphics g = Graphics.FromImage(result))
                    {
                        g.Clear(Color.White);
                        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                        g.DrawImage(source, new Rectangle(0, 0, 256, 256), crop, GraphicsUnit.Pixel);

                        Directory.CreateDirectory(FolderPath());
                        result.Save(FilePath(userId), ImageFormat.Png);
                    }
                }
            }
            catch (Exception)
            {
                return "That picture could not be read. Please try a different JPG or PNG.";
            }
            return null;
        }

        public static bool UsePreset(int userId, int number)
        {
            if (number < 1 || number > PresetCount) return false;
            string source = HttpContext.Current.Server.MapPath("~/Images/avatars/pixel" + number + ".png");
            if (!File.Exists(source)) return false;
            Directory.CreateDirectory(FolderPath());
            File.Copy(source, FilePath(userId), true);
            return true;
        }

        public static void Remove(int userId)
        {
            string file = FilePath(userId);
            if (File.Exists(file)) File.Delete(file);
        }
    }
}
