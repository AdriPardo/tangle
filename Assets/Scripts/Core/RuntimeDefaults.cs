using UnityEngine;

namespace Tangle.Core
{
    /// <summary>
    /// Applies mobile runtime defaults. Safe to call from any scene entry point.
    /// </summary>
    public static class RuntimeDefaults
    {
        public static void Apply()
        {
            QualitySettings.vSyncCount = 0;
            Application.targetFrameRate = ProductInfo.TargetFrameRate;
            Screen.sleepTimeout = SleepTimeout.NeverSleep;
            Screen.autorotateToLandscapeLeft = false;
            Screen.autorotateToLandscapeRight = false;
            Screen.autorotateToPortraitUpsideDown = false;
            Screen.autorotateToPortrait = true;
            Screen.orientation = ScreenOrientation.Portrait;
        }
    }
}
