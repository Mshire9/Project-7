//
//  TaskListViewController.swift
//

import UIKit

class TaskListViewController: UIViewController {

    // IB keeps these names/types exactly the same
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var emptyStateLabel: UILabel!

    var tasks = [Task]()

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.tableHeaderView = UIView()
        tableView.dataSource = self
        tableView.delegate = self
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        refreshTasks()
    }

    // Present the compose screen (no segues)
    private func presentCompose(for taskToEdit: Task?) {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        guard let composeVC = sb.instantiateViewController(withIdentifier: "TaskComposeVC")
                as? TaskComposeViewController else {
            print("❌ [AI] Could not instantiate TaskComposeVC")
            return
        }

        composeVC.taskToEdit = taskToEdit
        composeVC.onComposeTask = { [weak self] task in
            print("✅ [AI] onComposeTask: \(task.title)")
            let before = Task.getTasks().count
            task.save()
            let after = Task.getTasks().count
            print("📈 [AI] counts -> before: \(before), after: \(after)")
            self?.dismiss(animated: true)
            self?.refreshTasks()
        }

        let nav = UINavigationController(rootViewController: composeVC)
        present(nav, animated: true)
    }

    @IBAction func didTapNewTaskButton(_ sender: Any) {
        print("➕ [AI] + button tapped")
        presentCompose(for: nil)
    }

    // Refresh and sort (same sorting rules)
    private func refreshTasks() {
        var items = Task.getTasks()
        items.sort { lhs, rhs in
            if lhs.isComplete && rhs.isComplete {
                return (lhs.completedDate ?? .distantPast) < (rhs.completedDate ?? .distantPast)
            } else if !lhs.isComplete && !rhs.isComplete {
                return lhs.createdDate < rhs.createdDate
            } else {
                return !lhs.isComplete && rhs.isComplete
            }
        }
        tasks = items
        print("🔄 [AI] refreshTasks -> rows = \(tasks.count)")
        emptyStateLabel.isHidden = !tasks.isEmpty
        tableView.reloadSections(IndexSet(integer: 0), with: .automatic)
    }
}

// MARK: - Data Source
extension TaskListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        tasks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TaskCell",
                                                 for: indexPath) as! TaskCell
        let task = tasks[indexPath.row]
        cell.configure(with: task) { [weak self] updated in
            // TaskCell already toggled isComplete
            updated.save()
            self?.refreshTasks()
        }
        return cell
    }

    // Swipe to delete
    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            tasks.remove(at: indexPath.row)
            Task.save(tasks)
            tableView.deleteRows(at: [indexPath], with: .automatic)
            emptyStateLabel.isHidden = !tasks.isEmpty
        }
    }
}

// MARK: - Delegate
extension TaskListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        presentCompose(for: tasks[indexPath.row])
    }
}
