//
//  AITestViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 10/02/2026.
//

import UIKit

class AITestViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate  {

    //MARK: - OUTLIERS
    @IBOutlet weak var AILogo: UILabel!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var inputTextField: UITextField!
    @IBOutlet weak var sendButton: UIButton!
    //MARK: - variables

        var messages: [ChatMessage] = []
    //MARK: - VIEWDIDLOAD
        override func viewDidLoad() {
            super.viewDidLoad()
            AILogo.layer.cornerRadius = 14
            AILogo.layer.maskedCorners = [
                .layerMinXMinYCorner,
                .layerMaxXMinYCorner
            ]
            AILogo.layer.masksToBounds = true
            
            tableView.delegate = self
            tableView.dataSource = self

            inputTextField.delegate = self

            // Tap to dismiss keyboard
            let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            tableView.addGestureRecognizer(tap)
            
            // Set popup style
            self.modalPresentationStyle = .pageSheet
            if let sheet = self.sheetPresentationController {
                sheet.detents = [.medium(), .large()] // can adjust
                sheet.prefersGrabberVisible = true
            }
        }
    //MARK: - DISMISS HEYBOARD

        @objc func dismissKeyboard() {
            view.endEditing(true)
        }
    //MARK: - SEND BTN ACTION
        @IBAction func sendButtonTapped(_ sender: UIButton) {
            guard let text = inputTextField.text, !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }

                    let userMessage = ChatMessage(text: text, isUser: true)
                    messages.append(userMessage)
                    tableView.reloadData()
                    scrollToBottom()
                    inputTextField.text = ""
                    inputTextField.resignFirstResponder()
                    // Call AI
                   AIService.shared.sendMessage(text) { [weak self] result in
                       
                       guard let self = self else { return }
                       
                       switch result {
                           
                       case .success(let responseText):
                           let aiMessage = ChatMessage(text: responseText, isUser: false)
                           self.messages.append(aiMessage)
                           
                       case .failure(let error):
                           let errorMessage = ChatMessage(
                               text: "Error: \(error.localizedDescription)",
                               isUser: false
                           )
                           self.messages.append(errorMessage)
                       }
                       
                       self.tableView.reloadData()
                       self.scrollToBottom()
                   }
               }
    //MARK: - OUTLIERS
    func scrollToBottom() {
        if messages.count > 0 {
            let indexPath = IndexPath(row: messages.count - 1, section: 0)
            tableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
        }
    }

    // MARK: - TableView
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return messages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let message = messages[indexPath.row]
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ChatTableViewCell", for: indexPath) as? ChatTableViewCell else {
            return UITableViewCell()
    }

        cell.messageLabel.text = message.text
        cell.messageLabel.textColor = message.isUser ? .white : .black
        cell.bubbleView.backgroundColor = message.isUser ? .systemGray4 : UIColor.lightGray.withAlphaComponent(0.2)

        // Align left/right
        if message.isUser {
            cell.bubbleView.frame.origin.x = tableView.frame.width - cell.bubbleView.frame.width - 16
        } else {
            cell.bubbleView.frame.origin.x = 16
                }
            cell.selectionStyle = .none
                return cell
                }
    //MARK: - FUNC

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            sendButtonTapped(sendButton)
                return true
        }
}
