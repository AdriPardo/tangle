using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.UI;

namespace Tangle.UI
{
    /// <summary>
    /// Binds <see cref="InputSystemUIInputModule"/> to Assets/Input/Tangle.inputactions.
    /// Action references are created in code so the scene does not store importer sub-asset file IDs.
    /// Gameplay/SelectContainer is intentionally left unused.
    /// </summary>
    [DefaultExecutionOrder(-100)]
    public sealed class UiInputBinder : MonoBehaviour
    {
        [SerializeField] private InputActionAsset actionsAsset;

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

            if (actionsAsset == null)
            {
                Debug.LogError("Assign Assets/Input/Tangle.inputactions on UiInputBinder.", this);
                return;
            }

            var ui = actionsAsset.FindActionMap("UI", throwIfNotFound: false);
            if (ui == null)
            {
                Debug.LogError("Tangle input actions asset has no UI action map.", this);
                return;
            }

            module.actionsAsset = actionsAsset;
            module.point = InputActionReference.Create(ui.FindAction("Point", throwIfNotFound: true));
            module.leftClick = InputActionReference.Create(ui.FindAction("Click", throwIfNotFound: true));
            module.move = InputActionReference.Create(ui.FindAction("Navigate", throwIfNotFound: true));
            module.submit = InputActionReference.Create(ui.FindAction("Submit", throwIfNotFound: true));
            AssignOptional(ui, "Cancel", reference => module.cancel = reference);
            AssignOptional(ui, "ScrollWheel", reference => module.scrollWheel = reference);
            AssignOptional(ui, "RightClick", reference => module.rightClick = reference);
            AssignOptional(ui, "MiddleClick", reference => module.middleClick = reference);
            ui.Enable();
        }

        private static void AssignOptional(
            InputActionMap ui,
            string actionName,
            System.Action<InputActionReference> assign)
        {
            var action = ui.FindAction(actionName, throwIfNotFound: false);
            if (action != null)
            {
                assign(InputActionReference.Create(action));
            }
        }
    }
}
