//
//  selectServiceProviderViewController.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 12/04/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth
import FirebaseFirestoreCombineSwift

class selectServiceProviderViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    // MARK: - OUTLETS
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var serviceTypeLbl: UILabel!

    // MARK: - VARIABLES
    var providers: [service_providers] = []
    let db = Firestore.firestore()

    var selectedType: String?
    var selectedCategory: String?
    // MARK: - VIEWDIDLOAD
    override func viewDidLoad() {
        super.viewDidLoad()

        serviceTypeLbl.text = selectedType
        tableView.delegate = self
        tableView.dataSource = self

        fetchProviders()
    }
    // MARK: - TABLE VIEW FUNCS
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            return providers.count
        }

        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

            let cell = tableView.dequeueReusableCell(withIdentifier: "selectProviderCell", for: indexPath) as! selectProviderTableViewCell

            let provider = providers[indexPath.row]

            cell.serviceLabel.text = provider.name
            cell.locationLabel.text = provider.location
            cell.categoryLabel.text = selectedType
            cell.onBookTapped = {
                let provider = self.providers[indexPath.row]
                self.performSegue(withIdentifier: "bookNow1", sender: provider)
            }

            return cell
        }

        func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

            let selectedProvider = providers[indexPath.row]

            print("Selected provider:", selectedProvider.name)

        }
    
    // MARK: - PREPARE FUNC GO TO BOOKING SCREEN
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        print("🔥 SEGUE TRIGGERED")

        if segue.identifier == "bookNow1",
           let provider = sender as? service_providers,
           let vc = segue.destination as? BookingViewController {

            print("✅ Passing provider:", provider.name)

            vc.selectedProvider = provider
            vc.selectedProviderId = provider.id
        }
    }
    // MARK: - FETCH PROVIDER FUNC
    func fetchProviders() {

        guard let selectedType = selectedType else {
            print("selectedType is nil")
            return
        }

        print("RAW selectedType:", selectedType)

        db.collection("serviceProviders")
            .whereField("serviceType", arrayContains: selectedType)
            .getDocuments { snapshot, error in

                if let error = error {
                    print("Firestore error:", error)
                    return
                }

                guard let docs = snapshot?.documents else {
                    print("No docs returned")
                    return
                }

                print("FOUND:", docs.count)

                self.providers = docs.compactMap {
                    var provider = try? $0.data(as: service_providers.self)
                    provider?.id = $0.documentID
                    return provider
                }

                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
            }
    }
 }
