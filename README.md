# Hisaab – Daily Ledger & Tracker

A professional yet simple daily record and ledger app built with Flutter. Hisaab helps you track and manage your daily transactions, expenses, income, and data with ease.

## Features

### 📊 Spreadsheet-like Interface
- Create multiple sheets for different tracking purposes
- Column-based data organization with A1, B1 cell notation
- Add/edit/delete rows and columns dynamically
- Support for different data types: text, numbers, dates, images

### 🧮 Advanced Formula Support
- **Cell References**: Reference other cells using A1, B2 notation
- **Ranges**: Support for ranges like A1:A10 in functions
- **Functions**:
  - `SUM()` - Sum values across cells/ranges
  - `AVG()` - Calculate average
  - `MIN()` - Find minimum value
  - `MAX()` - Find maximum value
- **Arithmetic**: Support for +, -, *, / operations with proper operator precedence
- **Cycle Detection**: Automatically detects and prevents circular references

### 💾 Local Data Storage
- Hive database for fast, secure local storage
- Automatic data persistence
- No internet connection required

### 📄 PDF Export
- Export sheets as professional PDF documents
- Share PDFs directly from the app

### 🌍 Firebase Integration (Optional)
- Firebase Authentication (setup ready)
- Cloud Firestore support
- Cloud Storage integration

### 📱 Responsive Design
- Works on Android, iOS, macOS, Windows, Linux, and Web
- Material Design 3 interface
- Smooth animations and transitions

## Getting Started

### Prerequisites

- Flutter SDK 3.5.4 or higher
- Dart 3.5.4 or higher
- Android SDK (for Android development)
- Xcode (for iOS development)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/hisaaab.git
   cd hisaaab
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code with build_runner**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   ├── sheet_model.dart     # Sheet and column data models
│   ├── cell.dart            # Cell model with formula support
│   └── entry_model.dart     # Row/entry data model
├── views/
│   ├── home_screen.dart     # Sheet list screen
│   └── sheet_screen.dart    # Sheet editor screen
├── controllers/
│   └── sheet_controller.dart # State management with GetX
├── services/
│   ├── local_db_service.dart # Hive database service
│   └── pdf_export.dart       # PDF generation
├── widgets/
│   └── total_row.dart        # Summary/totals widget
├── utils/
│   ├── formula_engine.dart   # Formula parser and evaluator
│   └── pdf_export.dart       # PDF utilities
├── core/
│   ├── constants/            # App constants
│   ├── theme/                # Theme configuration
│   └── utils/                # Utility functions
└── assets/                   # Images and translations
```

## Core Components

### Formula Engine (`lib/utils/formula_engine.dart`)

The formula engine provides a powerful yet lightweight calculation system:

- **Cell References**: `=A1 + B1`
- **Ranges**: `=SUM(A1:A10)`
- **Nested Functions**: `=AVG(SUM(A1:A3), B1:B3)`
- **Complex Expressions**: `=(A1 + B1) * (C1 - D1) / 2`

### Sheet Model (`lib/models/sheet_model.dart`)

The data structure for sheets with support for:
- Multiple columns with different data types
- Dynamic rows with cell-level data
- Formula support for computed columns
- Metadata (timestamps, IDs)

### Local Database (`lib/services/local_db_service.dart`)

Built on Hive for:
- Type-safe, fast local storage
- Zero configuration setup
- Automatic schema versioning and migration

## Configuration

### Firebase Setup

To enable Firebase features:

1. Run FlutterFire CLI:
   ```bash
   flutterfire configure
   ```

2. Select your Firebase project and target platforms

3. Review generated `firebase_options.dart`

### Localization

Translation files are in `assets/translations/`. Currently supports:
- English (default)

To add new languages, add translation files and update localization configuration.

## Development

### Running Tests

```bash
flutter test
```

### Build Release APK

```bash
flutter build apk --release
```

### Build Release iOS App

```bash
flutter build ios --release
```

### Code Generation

After modifying models, regenerate code:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Dependencies

### Core Dependencies
- **flutter**: UI framework
- **get**: State management
- **hive**: Local database
- **firebase_core**: Firebase integration

### UI & Components
- **cupertino_icons**: iOS-style icons
- **flutter_slidable**: Swipeable actions
- **shimmer**: Loading animations

### Data & Storage
- **hive_generator**: Code generation for Hive
- **path_provider**: Platform paths
- **uuid**: Unique ID generation

### PDF & Export
- **pdf**: PDF generation
- **printing**: Print support

### Utilities
- **intl**: Internationalization
- **image_picker**: Image selection
- **permission_handler**: Permission management

## Known Limitations

1. **Circular Reference Detection**: Basic cycle detection; complex circular patterns may need optimization
2. **Large Sheets**: Performance optimization needed for sheets with 10,000+ rows
3. **Real-time Sync**: Firebase sync not yet implemented
4. **Offline Support**: Online features require internet connection

## Future Roadmap

- [ ] Real-time synchronization with Firebase
- [ ] Collaborative editing (multiple users)
- [ ] Advanced chart and visualization support
- [ ] Mobile-specific optimizations
- [ ] Formula autocomplete and suggestions
- [ ] Conditional formatting
- [ ] Data validation rules
- [ ] Import/export from Excel (.xlsx)
- [ ] Dark mode support
- [ ] Offline-first sync

## Troubleshooting

### Issue: "type 'Null' is not a subtype of type 'DataType'"

**Solution**: This occurs when opening old database files. The app automatically clears incompatible data:
1. Clear app data
2. Reinstall the app
3. Old sheets will need to be recreated

### Issue: Build failures during code generation

**Solution**:
```bash
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### Issue: Emulator not responding

**Solution**:
1. Stop the current build: `Ctrl+C`
2. Restart the emulator
3. Run again: `flutter run`

## Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For issues, questions, or suggestions:

1. Check existing [Issues](../../issues)
2. Create a new issue with detailed description
3. Include platform/device information
4. Provide reproduction steps

## Acknowledgments

- Flutter team for the amazing framework
- GetX for state management
- Hive for local database
- Firebase for backend services
- All contributors and users

## Contact

**Developer**: AJAY IRLE  
**Email**: ajay.irle321@gmail.com  
**LINKEDIN**: www.linkedin.com/in/ajay-irle-0505aj

Made with ❤️ by Ajay

**SCREENSHOTS**

<img width="422" height="969" alt="Screenshot 2025-11-13 214928" src="https://github.com/user-attachments/assets/50759ad1-c668-4825-b85d-f2683131a53b" />

<img width="497" height="925" alt="Screenshot 2025-11-13 215015" src="https://github.com/user-attachments/assets/25f629f1-1b40-49bb-b6be-6f498534dd8a" />

<img width="286" height="313" alt="Screenshot 2025-11-13 215053" src="https://github.com/user-attachments/assets/e43d9601-9c83-46d4-97ca-19ce9ce81e98" />

<img width="491" height="962" alt="Screenshot 2025-11-13 215310" src="https://github.com/user-attachments/assets/25956203-fe34-4768-95bb-7013988253a1" />




