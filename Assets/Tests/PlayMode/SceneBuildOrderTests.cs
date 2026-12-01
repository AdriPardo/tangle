using System.Collections;
using NUnit.Framework;
using Tangle.Core;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;

namespace Tangle.Tests.PlayMode
{
    public class SceneBuildOrderTests
    {
        [UnityTest]
        public IEnumerator BuildSettings_ListShellScenesInOrder()
        {
            Assert.AreEqual(0, SceneUtility.GetBuildIndexByScenePath("Assets/Scenes/Bootstrap.unity"));
            Assert.AreEqual(1, SceneUtility.GetBuildIndexByScenePath("Assets/Scenes/MainMenu.unity"));
            Assert.AreEqual(2, SceneUtility.GetBuildIndexByScenePath("Assets/Scenes/Gameplay.unity"));
            Assert.AreEqual("Bootstrap", SceneNames.Bootstrap);
            Assert.AreEqual("MainMenu", SceneNames.MainMenu);
            Assert.AreEqual("Gameplay", SceneNames.Gameplay);
            yield return null;
        }
    }
}
