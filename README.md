# Doc Scanner

A powerful Flutter-based document scanning application that leverages Google ML Kit for high-accuracy Text Recognition (OCR). The app is specifically designed to parse and extract information from bank passbooks and identity/payment cards.

## 🚀 Features

- **Smart Document Scanning**: Capture documents using the device camera or pick from the gallery.
- **Bank Passbook Parsing**: Automatically extracts critical banking details:
  - Account Holder Name
  - Account Number
  - IFSC Code
- **Card Scanning**: Extracts structured information from various cards.
- **Clean Architecture**: Built using a robust layered architecture (Data, Domain, Presentation) for scalability and maintainability.
- **Robust OCR**: Powered by `google_mlkit_text_recognition` for reliable data extraction.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev/)
- **State Management**: [flutter_bloc](https://pub.dev/packages/flutter_bloc)
- **Dependency Injection**: [get_it](https://pub.dev/packages/get_it) & [injectable](https://pub.dev/packages/injectable)
- **OCR Engine**: [Google ML Kit Text Recognition](https://pub.dev/packages/google_mlkit_text_recognition)
- **Camera Handling**: [camera](https://pub.dev/packages/camera) & [image_picker](https://pub.dev/packages/image_picker)
- **Code Generation**: [build_runner](https://pub.dev/packages/build_runner)
- **Testing**: [bloc_test](https://pub.dev/packages/bloc_test) & [mocktail](https://pub.dev/packages/mocktail)

## 📁 Project Structure

```text
lib/
├── core/              # Dependency injection, error handling, themes, and utility parsers
├── data/              # Models and Data Sources (OCR implementation)
├── domain/            # Entities and Use Cases (Business logic)
├── presentation/      # UI components (Blocs, Pages, Widgets)
└── main.dart          # Entry point
```

## 🏁 Getting Started

### Prerequisites

- Flutter SDK (latest stable version)
- Android Studio / VS Code
- An Android/iOS device (Camera features require a physical device)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/doc_scanner.git
   cd doc_scanner
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Generate injectable code:**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

## 🧪 Running Tests

```bash
flutter test
```

## 📝 License

This project is for internal/educational use. Refer to the license file for more details.
