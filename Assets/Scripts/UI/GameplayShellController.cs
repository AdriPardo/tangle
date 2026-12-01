using Tangle.Core;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Tangle.UI
{
    /// <summary>
    /// Placeholder gameplay scene used to prove navigation before the conveyor exists.
    /// </summary>
    public sealed class GameplayShellController : MonoBehaviour
    {
        private void Awake()
        {
            RuntimeDefaults.Apply();
        }

        public void ReturnToMenu()
        {
            SceneManager.LoadScene(SceneNames.MainMenu);
        }
    }
}
