namespace Tangle.Core
{
    /// <summary>
    /// Product identity and layout constants shared by the shell and tests.
    /// Balance values for scoring and difficulty do not belong here.
    /// </summary>
    public static class ProductInfo
    {
        public const string Name = "TANGLE";
        public const string Tagline = "A simple game. One more round.";

        /// <summary>
        /// First save-file version. Persistence itself is implemented in a later phase.
        /// </summary>
        public const int SaveVersion = 1;

        public const int ReferenceWidth = 1080;
        public const int ReferenceHeight = 1920;
        public const int TargetFrameRate = 60;
    }
}
