import UIKit

/// UIKit chooses the successor. Ask only once per focused document so repeated
/// editing callbacks cannot cycle through keyboards if the host keeps us active.
struct InputModeHandoff {
    private var lastRequest: UUID?

    mutating func shouldAdvance(document: UUID, keyboardType: UIKeyboardType?,
                                contentType: UITextContentType?, secure: Bool) -> Bool {
        let numeric: Bool
        switch keyboardType {
        case .numberPad, .asciiCapableNumberPad, .decimalPad, .phonePad, .namePhonePad:
            numeric = true
        default:
            numeric = false
        }
        let protectedTypes: [UITextContentType] = [
            .password, .newPassword, .oneTimeCode, .creditCardNumber,
            .creditCardExpiration, .creditCardExpirationMonth, .creditCardExpirationYear,
            .creditCardSecurityCode, .creditCardName, .creditCardGivenName,
            .creditCardMiddleName, .creditCardFamilyName, .creditCardType
        ]
        guard secure || numeric || contentType.map(protectedTypes.contains) == true else {
            lastRequest = nil
            return false
        }
        guard document != lastRequest else { return false }
        lastRequest = document
        return true
    }
}
