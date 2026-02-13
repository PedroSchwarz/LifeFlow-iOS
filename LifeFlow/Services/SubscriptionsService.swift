//
//  SubscriptionsService.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 13/02/26.
//

import Foundation
import StoreKit

/// A service responsible for querying the user's subscription status using StoreKit 2.
public final class SubscriptionsService {
    public static let shared = SubscriptionsService()
    private init() {}
    
    /// The product identifier for the premium annual subscription.
    let premiumAnnualProductID = "br.com.pedroschwarz.LifeFlow.subscription.premium.annual"
    
    /// Returns true if the user currently has an active premium annual subscription entitlement.
    ///
    /// This checks the user's current entitlements on-device using StoreKit 2.
    /// - Returns: `true` if the entitlement is verified and active; otherwise `false`.
    public func isPremiumAnnualActive() async -> Bool {
        // Iterate over the user's current entitlements.
        for await result in Transaction.currentEntitlements {
            // Verify the transaction (ensures it's signed by Apple and not tampered).
            guard case .verified(let transaction) = result else { continue }
            
            // Match on the product identifier we're interested in.
            guard transaction.productID == premiumAnnualProductID else { continue }
            
            // Ensure the transaction is not revoked and not expired.
            let isRevoked = (transaction.revocationDate != nil)
            let isExpired = (transaction.expirationDate?.timeIntervalSinceNow ?? .infinity) <= 0
            
            if !isRevoked && !isExpired {
                return true
            }
        }
        
        return false
    }
}
