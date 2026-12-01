using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.UI;

namespace Tangle.UI
{
    /// <summary>
    /// Adds <see cref="InputSystemUIInputModule"/> at runtime and binds Resources/Tangle.
    /// The scene does not serialize package script GUIDs, so UI input survives package upgrades.
    /// </summary>
    [DefaultExecutionOrder(-100)]
    public sealed class UiInputBinder : MonoBehaviour
    {
        private const string ActionsResourcePath = "Tangle";

        private void Awake()
        {
            if (GetComponent<EventSystem>() == null)
            {
                Debug.LogError("UiInputBinder requires an EventSystem on the same GameObject.", this);
                return;
            }

            var module = GetComponent<InputSystemUIInputModule>();
            if (module == null)
            {
                module = gameObject.AddComponent<InputSystemUIInputModule>();
            }

            var actions = Resources.Load<InputActionAsset>(ActionsResourcePath);
            if (actions == null)
            {
                Debug.LogError("Missing Resources/Tangle input actions asset.", this);
                return;
            }

            var ui = actions.FindActionMap("UI", throwIfNotFound: false);
            if (ui == null)
            {
                Debug.LogError("Tangle input actions asset has no UI action map.", this);
                return;
            }

            module.actionsAsset = actions;
            module.point = InputActionReference.Create(ui.FindAction("Point", throwIfNotFound: true));
            module.leftClick = InputActionReference.Create(ui.FindAction("Click", throwIfNotFound: true));
            module.move = InputActionReference.Create(ui.FindAction("Navigate", throwIfNotFound: true));
            module.submit = InputActionReference.Create(ui.FindAction("Submit", throwIfNotFound: true));
            module.cancel = InputActionReference.Create(ui.FindAction("Cancel", throwIfNotFound: true));
            module.scrollWheel = InputActionReference.Create(ui.FindAction("ScrollWheel", throwIfNotFound: true));
            module.rightClick = InputActionReference.Create(ui.FindAction("RightClick", throwIfNotFound: true));
            module.middleClick = InputActionReference.Create(ui.FindAction("MiddleClick", throwIfNotFound: true));
            ui.Enable();
        }
    }
}
