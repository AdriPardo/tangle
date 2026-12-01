using UnityEngine;
using UnityEngine.SceneManagement;

namespace Tangle.Core
{
    /// <summary>
    /// Entry point placed only in the Bootstrap scene.
    /// Applies runtime defaults, then loads the main menu. Contains no gameplay rules.
    /// </summary>
    public sealed class AppBootstrap : MonoBehaviour
    {
        private void Awake()
        {
            RuntimeDefaults.Apply();
        }

        private void Start()
        {
            SceneManager.LoadScene(SceneNames.MainMenu);
        }
    }
}
