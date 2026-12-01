using NUnit.Framework;
using Tangle.Core;

namespace Tangle.Tests.EditMode
{
    public class ProjectFoundationTests
    {
        [Test]
        public void ProductIdentity_MatchesSpecification()
        {
            Assert.AreEqual("TANGLE", ProductInfo.Name);
            Assert.AreEqual("A simple game. One more round.", ProductInfo.Tagline);
            Assert.AreEqual(1, ProductInfo.SaveVersion);
        }

        [Test]
        public void ReferenceLayout_IsPortraitMobile()
        {
            Assert.AreEqual(1080, ProductInfo.ReferenceWidth);
            Assert.AreEqual(1920, ProductInfo.ReferenceHeight);
            Assert.Greater(ProductInfo.ReferenceHeight, ProductInfo.ReferenceWidth);
            Assert.AreEqual(60, ProductInfo.TargetFrameRate);
        }

        [Test]
        public void SceneNames_MatchBuildOrderContract()
        {
            Assert.AreEqual("Bootstrap", SceneNames.Bootstrap);
            Assert.AreEqual("MainMenu", SceneNames.MainMenu);
            Assert.AreEqual("Gameplay", SceneNames.Gameplay);
        }
    }
}
