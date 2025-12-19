# BuyedMe

An iOS e-commerce app for browsing and purchasing pharmaceutical products.

## How to Run

### Prerequisites
- Xcode 15.0 or later
- iOS 13.0 or later

### Steps
1. Open the project in Xcode:
   ```bash
   open BuyedMe.xcodeproj
   ```

2. Build and run the project:
   - Press `Cmd + R` or click the Run button

## Framework & State Management

### Framework
- **UIKit**: Chosen for its granular control over UI components and broad compatibility across iOS versions
- **iOS Deployment Target**: iOS 13.0+

### State Management
- **Combine Framework**: Leveraged for reactive state management, allowing for clean data binding between the logic and UI layers.
- **MVVM Architecture**: The project strictly follows the MVVM (Model-View-ViewModel) pattern:
  - ViewModels: Act as the single source of truth, utilizing @Published properties to broadcast state changes.
  - Data Binding: ViewControllers subscribe to ViewModel updates via Combine, ensuring the UI stays in sync with the underlying data

### Key Dependencies
- **Firebase** (Analytics, Crashlytics, Performance) - Integrated but not fully configured
- **IQKeyboardManagerSwift** - For automatic keyboard management

## Trade-offs & Future Improvements

### Current Trade-offs

1. **UIKit vs SwiftUI**: Using UIKit instead of SwiftUI means more boilerplate code but provides more control and compatibility with older iOS versions.

2. **Memory-Based Cart**: Cart state is managed in-memory. While this is highly performant, it does not persist across app restarts (no Core Data/UserDefaults integration yet).

3. **Static Data Source**: To ensure a stable testing environment, products are currently served via a local products.json. This bypasses network latency but limits dynamic content.

### What Would Be Improved With More Time

1. **Complete Order Flow**: Implement the checkout process with order confirmation (payment, print)

2. **Data Persistence**: 
   - Implement Core Data or UserDefaults to persist cart between app sessions
   - Cache product data locally for offline access

3. **API Integration**: Replace local JSON with a real REST API backend

4. **Code Quality**:
   - Implement dependency injection container
   - Add protocol-based abstractions for services
   - Add comprehensive error handling

5. **User Experience**:
   - Add loading indicators during data fetch
   - Implement pull-to-refresh
   - Add product detail view

6. **Firebase Integration**: Fully configure and utilize Firebase Analytics, Crashlytics, and Performance monitoring
