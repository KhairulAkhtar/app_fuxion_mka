# AppFuxion Campaign Health Monitoring

Campaign Monitoring & Alerting App for internal operations.

# Candidate

Mohd Khairul Akhtar  
01126354420  
khairulakhtar96@gmail.com  

# App Guide

The app is develop using Flutter & Dart. Clone this repository and follow the setup below to run. 

#### Setup Environment

Flutter SDK : **3.38.3**  
Dart SDK : **3.10.1**  
Android SDK : **36.1.0**  
Android Studio : **2024.2.1 Ladybug - Patch 3**  
Java/JDK: **17**  
VS Code : **1.145.3**  

# Business Logic

- User required use biometric to enter the app.  
- Once enter app will receive local notification for high failure campaign with above 20% rate failure.  
- User view summary active, healthy and high failure total campaign.  
- User view list of active campaign with details such as campaign name, tenant, total sent, total failed, total pending and status healthy or high failure with color indication.  
- On click high failure campaign card trigger local notification again to simulate the notification for high failure campaign.  
- Click notification icon to view notification preview with option of device width and notification state including for rich media.  

# Reference

- Video : Can download app flow video here [App Flow Video](assets/appfuxion_app_flow.mp4).  
- Android APK : Can download android apk here [Android APK](assets/appfuxion_mka_v1.0.0+1.apk).  
- Engineering Notes : Can view engineering notes here [Engineering Notes](ENGINEERING_NOTES.md).  
- System Design : Can donwload system design docs here [System Design](assets/system_design.docx).  
