# 🍕 DoorDash Clone - Flutter Food Delivery App

<p align="center">
  <img src="https://github.com/user-attachments/assets/5920b32a-af64-465d-9994-7d52e9d2a968" width="250" />
  <img src="https://github.com/user-attachments/assets/f1bd0306-ca31-4166-8258-783871b8dbac" width="250" />
  <img src="https://github.com/user-attachments/assets/252d3da4-5328-4932-a95b-d417c191b4a6" width="250" />
</p>

<p align="center">
  <img src="https://github.com/user-attachments/assets/439579fe-0eaf-4171-b8ae-c93e87d395e0" width="250" />
  <img src="https://github.com/user-attachments/assets/b4bb582b-7506-4740-bdb3-c977e3c1614c" width="250" />
  <img src="https://github.com/user-attachments/assets/26cd749b-e14a-4477-85a7-634f52442304" width="250" />
</p>

<p align="center">
  <img src="https://github.com/user-attachments/assets/b80964f6-b73d-40e1-90d0-234f58c3af67" width="250" />
  <img src="https://github.com/user-attachments/assets/0089bf50-eb0a-4890-8b2a-226cbedac8c4" width="250" />
</p>


A complete, feature-rich DoorDash clone built with Flutter, featuring a professional UI and comprehensive food delivery functionality.

## 🚀 Features

### 🏠 **Home Screen**
- Beautiful restaurant listings with ratings and categories
- Promotional banners for featured restaurants
- Quick delivery/pickup toggle
- Category browsing with custom icons
- Featured and nearby restaurant sections

### 🔍 **Search & Discovery**
- Real-time search functionality
- Advanced filtering (rating, delivery time, cuisine type)
- Category-based browsing
- Popular searches and cuisine types
- Empty state handling

### 🛒 **Shopping Cart**
- Add/remove items with quantity control
- Order summary with taxes, fees, and totals
- Promo code system with validation
- Minimum order requirements
- Cross-restaurant cart protection

### 💳 **Payment System**
- **Credit Card**: Full form validation with real-time formatting
- **Venmo**: Social payment integration
- **PayPal**: Digital wallet connection
- Saved payment methods management
- Secure payment processing simulation

### 📦 **Order Management**
- Complete checkout flow with address selection
- Tip calculator with preset amounts
- Delivery time scheduling
- Order confirmation with tracking
- Real-time order progress tracking

### 🚗 **Order Tracking**
- 5-stage delivery tracking system
- Driver information and contact options
- Restaurant details and ratings
- Live progress updates
- Order rating and feedback

### 👤 **User Profile**
- Account management interface
- Address and payment method management
- Order history access
- Settings and preferences

## 🛠 Tech Stack

- **Framework**: Flutter 3.8+
- **State Management**: Provider Pattern
- **UI**: Material Design 3 with custom theming
- **Fonts**: Google Fonts (Inter)
- **Images**: Cached Network Images with Shimmer loading
- **Navigation**: Material Page Routes
- **Form Validation**: Custom validators with real-time formatting

## 📱 Screenshots

*Add your app screenshots here*

## 🎨 Design Features

- **Professional DoorDash-inspired UI** with red (#FF3008) primary color
- **Responsive layouts** that work on all screen sizes
- **Smooth animations** and loading states
- **Custom shadows and gradients** for depth
- **Shimmer loading effects** for better UX
- **Error handling** with user-friendly messages

## 🏗 Architecture

```
lib/
├── constants/          # App colors, themes, and constants
├── models/            # Data models (Restaurant, Food, User, Order, Cart)
├── providers/         # State management with Provider
├── screens/           # All app screens
├── services/          # Mock data and API services
├── utils/            # Utility functions
└── widgets/          # Reusable custom widgets
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.8 or higher)
- Dart SDK
- Android Studio / VS Code
- Android/iOS device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/brambrc/doordash-recreate.git
   cd doordash-recreate
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## 📦 Dependencies

```yaml
dependencies:
  provider: ^6.1.2              # State management
  google_fonts: ^6.2.1          # Custom fonts
  cached_network_image: ^3.3.1  # Image caching
  flutter_rating_bar: ^4.0.1    # Star ratings
  shimmer: ^3.0.0               # Loading animations
  intl: ^0.19.0                 # Internationalization
  uuid: ^4.4.0                  # Unique ID generation
```

## 🌟 Key Features Implementation

### Payment Processing
- **Multiple payment methods** with form validation
- **Input formatters** for cards, phone numbers, dates
- **Security indicators** and trust badges
- **Realistic payment simulation** with loading states

### Order Tracking
- **Real-time progress updates** with automatic progression
- **Driver information** with contact options
- **Interactive timeline** showing order status
- **Rating system** for completed orders

### Cart Management
- **Cross-restaurant validation** to maintain cart integrity
- **Dynamic pricing** with taxes, fees, and tips
- **Promo code system** with validation
- **Minimum order enforcement**

## 🎯 Future Enhancements

- [ ] Real-time location tracking
- [ ] Push notifications
- [ ] Social features and reviews
- [ ] Advanced search filters
- [ ] Loyalty program integration
- [ ] Multi-language support

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Design inspiration from DoorDash
- Icons from Material Design
- Images from Unsplash
- Flutter community for amazing packages

---

**Built with ❤️ using Flutter**

*This is a educational project created to demonstrate Flutter development skills and is not affiliated with DoorDash Inc.*
