using Tangle.Core;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Tangle.UI
{
    /// <summary>
    /// Main-menu shell. Play opens the gameplay scene, which is a placeholder until Phase 1.
    /// </summary>
    public sealed class MainMenuController : MonoBehaviour
    {
        private void Awake()
        {
            RuntimeDefaults.Apply();
        }

        public void Play()
        {
            SceneManager.LoadScene(SceneNames.Gameplay);
        }
    }
}
