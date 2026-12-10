using System;

namespace Pythonic
{
    public static class AutoModerator
    {
        public static bool AiEnabled
        {
            get { return Util.GetSetting("AiModeration", "1") == "1"; }
        }

        public static string Decide(string text, out string reason)
        {
            reason = null;

            if (Util.GetSetting("AutoApproveComments", "0") == "1") return "Approved";
            if (!AiEnabled) return "Pending";

            if (string.IsNullOrWhiteSpace(text)) return "Approved";

            if (!Gemini.IsConfigured)
            {
                reason = "AI check unavailable";
                return "Pending";
            }

            try
            {
                string why;
                if (Gemini.IsSafeContent(text, out why)) return "Approved";
                reason = why;
                return "Pending";
            }
            catch (GeminiException)
            {
                reason = "AI check unavailable";
                return "Pending";
            }
        }
    }
}
