//
//  TaskComposeViewController.swift
//

import UIKit

class TaskComposeViewController: UIViewController {

    // MARK: - Outlets (same names for IB)
    @IBOutlet weak var titleField: UITextField!
    @IBOutlet weak var noteField: UITextField!
    @IBOutlet weak var datePicker: UIDatePicker!

    // MARK: - Inputs/Outputs (same API)
    var taskToEdit: Task?
    var onComposeTask: ((Task) -> Void)?

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        populateIfEditing()
    }


    @IBAction func didTapDoneButton(_ sender: Any) {
        let rawTitle = titleField.text ?? ""
        let title = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines)

        print("✅ Done tapped, title=\(title.isEmpty ? "nil/empty" : title)")

        guard !title.isEmpty else {
            presentAlert(title: "Oops...", message: "Make sure to add a title!")
            titleField.becomeFirstResponder()
            return
        }

        let note = noteField.text
        let date = datePicker.date

        var task = taskToEdit ?? Task(title: title, note: note, dueDate: date)
        task.title = title
        task.note = note
        task.dueDate = date

        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onComposeTask?(task) // TaskListVC will save, dismiss, refresh
    }

    @IBAction func didTapCancelButton(_ sender: Any) {
        dismiss(animated: true)
    }
}

// MARK: - Private
private extension TaskComposeViewController {

    func configureUI() {
        // Keep the same screen titles as before
        self.title = taskToEdit == nil ? "New Task" : "Edit Task"

        // Better text-field UX
        titleField.delegate = self
        noteField.delegate = self
        titleField.returnKeyType = .next
        noteField.returnKeyType = .done

        // Date picker style (safe for iOS 14+; otherwise ignored)
        if #available(iOS 14.0, *) {
            datePicker.preferredDatePickerStyle = .compact
        }
    }

    func populateIfEditing() {
        guard let task = taskToEdit else { return }
        titleField.text = task.title
        noteField.text = task.note
        datePicker.date = task.dueDate
    }

    func presentAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITextFieldDelegate
extension TaskComposeViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === titleField {
            noteField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }
}
