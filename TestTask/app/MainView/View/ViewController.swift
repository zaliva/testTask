import UIKit

protocol ViewControllerProtocol: NSObjectProtocol {
    func showAlert(msg: String)
}

class ViewController: UIViewController {
    private var viewModel: MainViewModel?

    override func viewDidLoad() {
        super.viewDidLoad()
        viewModel = MainViewModel(view: self)
        viewModel?.startCollecting()
    }
}

extension ViewController: ViewControllerProtocol {
    func showAlert(msg: String) {
        let alert = UIAlertController(title: "Info", message: msg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
