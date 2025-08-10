# MediSchedular

MediSchedular is a Flutter-based application designed to make booking doctor appointments seamless and convenient. Users can browse doctors by specialization, view their availability, clinic timings, location, charges, and book appointments. The app supports both online payment via Razorpay (test API key used) and pay-at-clinic options. Users receive confirmation emails upon booking and can view or download a PDF receipt.

## Features
- Login via email and OTP
- Register using name, mobile number, and email with OTP verification (emailJs)
- Email functionality using EmailJS
- Browse doctors by specialization
- Recommend doctor based on symptoms
- View doctor details including availability, clinic timings, location, and charges
- Book appointments by providing date, patient name, gender, and age
- Payment options: Online via Razorpay(Monk/Testing API) or Pay at Clinic
- Receive booking confirmation email
- View and download PDF receipt


## Tech Stack
- **Framework:** Flutter
- **State Management:** GetX
- **Local Data Storage:** Hive
- **Email Services:** EmailJS
- **Payment Gateway:** Razorpay (Test API key)
- **Data:** Pre-defined JSON file for doctors

## Screens
- Splash
- Login
- Register
- Home
- UserProfile
- Schedule
- Doctor Details
- Book Appointment
- Confirm Appointment

## Services
- Email Services
- Local Storage Services

## Models
- Doctors
- Symptoms
- User (with Hive storage)
- Appointment (per user)

## Controllers
- Home Screen Controller (manages state of the home screen)

## Flutter Packages Used
```
shared_preferences: ^2.5.3
cached_network_image: ^3.4.1
url_launcher: ^6.3.2
get: ^4.7.2
hive: ^2.2.3
path_provider: ^2.1.5
hive_flutter: ^1.1.0
intl: ^0.20.2
table_calendar: ^3.2.0
razorpay_flutter: ^1.4.0
http: ^1.2.2
pdf: ^3.11.3
pdfx: ^2.9.2
printing: ^5.14.2
```
