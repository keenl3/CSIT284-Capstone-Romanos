# capstone_romanos

**Course:** Clinical Visit Log(X0) 
**Student:** Queenly Joy C. Romanos 
**Workstation:** Workstation #10
**Repository:** [CSIT284-Capstone-Romanos](https://github.com/keenl3/CSIT284-Capstone-Romanos)

## Project Overview
**A Flutter mobile application designed to streamline campus clinic check-ins. Students can log a clinic visit by entering their student ID/name and current symptoms with an automatic timestamp, while clinic nurses can view the active patient queue in real time and mark visits as attended.

### Scope Boundaries
- **Role Focus:** Nurse desk queue management with an integrated student check-in form.
- **Excluded by Design:** Complex user authentication, clinical medical records/diagnoses, and medicine inventory tracking.

---

## Features Implemented
- **Nurse Desk Access Screen (`WelcomeScreen`):** Lightweight station check-in allowing the nurse on duty to enter their name and clinic station without complex auth.
- **Live Queue & Tabbed Navigation (`NurseQueueScreen`):** Uses `DefaultTabController` to separate active visits into **In Queue** and **Attended** tabs with real-time item counts.
- **Full Firebase Realtime Database CRUD (`http` REST API):**
  - **Create (`POST`):** Log incoming student visits with Student ID, Student Name, Symptom, and automatic timestamp (`LogVisitScreen`).
  - **Read (`GET`):** Fetch and sort clinic visits chronologically from Firebase, with automatic dummy data seeding when the database is empty.
  - **Update (`PATCH`):** Toggle attendance status via checkbox (moving records between tabs) and edit visit details via an interactive modal dialog.
  - **Delete (`DELETE`):** Swipe individual visit cards to remove them, or batch-clear all completed visits using the **Clear Attended** confirmation dialog.
- **Real-Time Search Filtering:** Filter both waiting and attended queues by student name or student ID.
- **Custom Material 3 Theme:** Styled with a custom Graphite (`#22252A`), Mist Blue (`#CCDCEF`), and Coral Pink (`#FF6674`) color palette.

---

## Project Structure
```text
capstone_romanos/
└── lib/
    ├── main.dart
    ├── firebase_url.dart
    ├── models/
    │   └── clinical_visit.dart
    ├── screens/
    │   ├── welcome_screen.dart
    │   ├── nurse_queue_screen.dart
    │   └── log_visit_screen.dart
    └── widgets/
        └── visit_card.dart