using Tangle.Core;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Tangle.Gameplay
{
    /// <summary>
    /// Placeholder gameplay scene. No conveyor, scoring, or lives.
    /// Returns to the main menu so the shell can be tested by hand.
    /// </summary>
    public sealed class GameplayPlaceholderController : MonoBehaviour
    {
        private void Awake()
        {
            RuntimeDefaults.Apply();
        }

        public void LoadMainMenu()
        {
            SceneManager.LoadScene(SceneNames.MainMenu);
        }
    }
}
