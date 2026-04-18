//
//  SceneDelegate.swift
//  Rakserve2
//
//  Created by Noof Alamiri on 02/02/2026.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    
    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {

        guard let windowScene = (scene as? UIWindowScene) else { return }

        let window = UIWindow(windowScene: windowScene)
        self.window = window

        let storyboard = UIStoryboard(name: "Main", bundle: nil)

        // 1️⃣ ALWAYS show loading first
        let loadingVC = storyboard.instantiateViewController(withIdentifier: "LoadingViewController")
        window.rootViewController = loadingVC
        window.makeKeyAndVisible()

        // 2️⃣ check auth in background
        guard let user = Auth.auth().currentUser else {

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                
                let storyboard = UIStoryboard(name: "Main", bundle: nil)

                let tabBarVC = storyboard.instantiateViewController(withIdentifier: "CustomerTabBar")

                window.rootViewController = tabBarVC
                window.makeKeyAndVisible()
            }

            return
        }

        let db = Firestore.firestore()

        db.collection("users").document(user.uid).getDocument { snapshot, error in

            let role = snapshot?.data()?["role"] as? String ?? ""

            DispatchQueue.main.async {

                let vc: UIViewController

                if role == "provider" {
                    vc = storyboard.instantiateViewController(withIdentifier: "ProviderTabBar")
                } else {
                    vc = storyboard.instantiateViewController(withIdentifier: "CustomerTabBar")
                }

                window.rootViewController = vc
            }
        }
    }
    
    /*func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        guard let _ = (scene as? UIWindowScene) else { return }
    }*/
    /*  func scene(_ scene: UIScene,
                   willConnectTo session: UISceneSession,
                   options connectionOptions: UIScene.ConnectionOptions) {

            guard let windowScene = (scene as? UIWindowScene) else { return }

            let window = UIWindow(windowScene: windowScene)
            let storyboard = UIStoryboard(name: "Main", bundle: nil)

            if let user = Auth.auth().currentUser {
                // ✅ Logged in, check role from Firestore
                let db = Firestore.firestore()
                db.collection("users").document(user.uid).getDocument { snapshot, error in
                    guard let data = snapshot?.data(), let role = data["role"] as? String else {
                        // fallback to Home if role not found
                        let homeVC = storyboard.instantiateViewController(withIdentifier: "HomeViewController")
                        window.rootViewController = homeVC
                        self.window = window
                        window.makeKeyAndVisible()
                        return
                    }

                    if role == "provider" {
                        let providerTab = storyboard.instantiateViewController(withIdentifier: "ProviderTabBar")
                        window.rootViewController = providerTab
                    } else {
                        let customerTab = storyboard.instantiateViewController(withIdentifier: "CustomerTabBar")
                        window.rootViewController = customerTab
                    }

                    self.window = window
                    window.makeKeyAndVisible()
                }
            } else {
                // ✅ Not logged in → show home/login screen
                let homeVC = storyboard.instantiateViewController(withIdentifier: "HomePageViewController")
                window.rootViewController = homeVC
                self.window = window
                window.makeKeyAndVisible()
            }
        }*/
    
    
    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }
    
    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }
    
    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }
    
    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }
    
    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
        
        // Save changes in the application's managed object context when the application transitions to the background.
        
        func saveContext() {
            // Core Data not enabled yet
            // This prevents build errors

        }
    }
    
}
