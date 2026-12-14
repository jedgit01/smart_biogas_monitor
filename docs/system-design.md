# Smart Biogas Monitor — System Design

This document describes the current Flutter application and distinguishes the
local prototype from planned Firebase Realtime Database integration. Mermaid
diagrams render in compatible Markdown viewers.

## System architecture

```mermaid
flowchart LR
    subgraph Client["Flutter client"]
        UI["Flutter screens<br/>Auth / Home / History / Settings"]
        Repos["Repository interfaces"]
        Local["Local mock repositories<br/>profile / preferences / sensors / history"]
        RTDBAdapter["Future Realtime Database adapter<br/>not implemented or connected"]
        AuthSDK["Firebase Authentication SDK"]
        Auth["Firebase Authentication"]
        Reports["Local PDF report generation"]
        Links["App Links<br/>password reset routing"]
    end

    UI --> Repos
    Repos --> Local
    Repos -. "future implementation" .-> RTDBAdapter
    RTDBAdapter -. "future integration" .-> RTDB[("Firebase Realtime Database")]
    UI --> AuthSDK
    AuthSDK <--> Auth
    UI --> Reports
    Links --> UI
```

### Runtime responsibilities

- `main.dart` initializes Firebase Core and configures app links for password
  reset actions. Firebase Authentication remains responsible for registration,
  sign-in, sign-out, and password reset/change operations.
- Profile display name, notification preferences, safety thresholds, planned
  sensor configuration, and sensor/equipment history use local repositories.
  These repositories require no Firebase database connection.
- Home and History show explicitly labeled mock readings and records. They are
  not live sensor measurements and are not synchronized to a database.
- Sensor and equipment reports are generated from the local history repository
  and rendered as PDFs on the device.
- Firebase Realtime Database is the selected future persistence target, but no
  RTDB SDK, adapter, or connection is currently configured. Cloud Firestore is
  not used.
- Sensor ingestion, alert evaluation/delivery, calibration procedures, and
  live equipment control are not implemented.

## UML — use-case diagram

```mermaid
flowchart LR
    Operator([Operator])
    AuthService([Firebase Authentication])
    Operator --> UC1((Register / sign in))
    Operator --> UC2((View mock monitoring data))
    Operator --> UC3((Review local history and reports))
    Operator --> UC4((Edit local profile display name))
    Operator --> UC5((Configure local notification preferences))
    Operator --> UC6((Configure safety thresholds))
    Operator --> UC7((View planned sensor configuration))
    Operator --> UC8((Review calibration placeholders))
    Operator --> UC9((Change password))
    UC1 <--> AuthService
    UC9 <--> AuthService
```

## UML — class diagram

```mermaid
classDiagram
    class SettingsScreen
    class ProfileScreen
    class NotificationPreferencesScreen
    class SafetyThresholdsScreen
    class SensorConfigurationScreen
    class SensorCalibrationScreen
    class AccountService {
        +loadProfile()
        +saveDisplayName(displayName)
    }
    class LocalAccountService
    class CredentialService {
        +changePassword(currentPassword, newPassword)
    }
    class FirebaseCredentialService
    class NotificationPreferencesService {
        +load()
        +save(preferences)
    }
    class LocalNotificationPreferencesService
    class SafetyThresholdService {
        +load()
        +save(thresholds)
    }
    class LocalSafetyThresholdService
    class SensorConfigurationService {
        +loadConfiguration()
    }
    class LocalMockSensorConfigurationService
    class SensorHistoryRepository {
        +watchLatest(sensorId)
        +watchHistory(sensorId, start, end)
        +getHistory(sensorId, start, end)
        +watchEquipmentHistory(equipment, start, end)
        +recordEquipmentState(equipment, state, timestamp)
    }
    class LocalMockSensorHistoryRepository
    class SensorReading {
        +value
        +unit
        +timestamp
        +fromMap(data)$
    }
    class EquipmentEvent {
        +state
        +timestamp
        +fromMap(data, equipment)$
    }

    SettingsScreen --> ProfileScreen
    SettingsScreen --> NotificationPreferencesScreen
    SettingsScreen --> SafetyThresholdsScreen
    SettingsScreen --> SensorConfigurationScreen
    SettingsScreen --> SensorCalibrationScreen
    ProfileScreen --> AccountService
    AccountService <|.. LocalAccountService
    CredentialService <|.. FirebaseCredentialService
    NotificationPreferencesScreen --> NotificationPreferencesService
    NotificationPreferencesService <|.. LocalNotificationPreferencesService
    SafetyThresholdsScreen --> SafetyThresholdService
    SafetyThresholdService <|.. LocalSafetyThresholdService
    SensorConfigurationScreen --> SensorConfigurationService
    SensorConfigurationService <|.. LocalMockSensorConfigurationService
    SensorHistoryRepository <|.. LocalMockSensorHistoryRepository
    LocalMockSensorHistoryRepository --> SensorReading
    LocalMockSensorHistoryRepository --> EquipmentEvent
```

## ERD — planned Realtime Database data model

The following is a logical future schema, not an active database structure.
Do not treat mock values as persisted records.

```mermaid
erDiagram
    AUTH_USER ||--o| PROFILE : "uid"
    AUTH_USER ||--o| NOTIFICATION_PREFERENCES : "uid"
    AUTH_USER ||--o{ SENSOR_THRESHOLD : "uid"
    SENSOR_DEFINITION ||--o{ SENSOR_READING : "sensorId"
    MONITORED_EQUIPMENT ||--o{ EQUIPMENT_EVENT : "equipmentId"
    SENSOR_DEFINITION ||--o{ CALIBRATION_RECORD : "sensorId"

    AUTH_USER {
        string uid PK
        string email
        string displayName
    }
    PROFILE {
        string uid PK
        string displayName
    }
    NOTIFICATION_PREFERENCES {
        boolean inAppNotifications
        boolean pushNotifications
        boolean warningAlerts
        boolean criticalAlerts
        boolean systemUpdates
    }
    SENSOR_THRESHOLD {
        string sensorId PK
        number lowerLimit
        number upperLimit
    }
    SENSOR_DEFINITION {
        string sensorId PK
        string name
        string type
        string unit
    }
    SENSOR_READING {
        string readingId PK
        string sensorId
        number value
        string unit
        datetime timestamp
    }
    MONITORED_EQUIPMENT {
        string equipmentId PK
        string name
        string activeState
        string inactiveState
    }
    EQUIPMENT_EVENT {
        string eventId PK
        string equipmentId
        string state
        datetime timestamp
    }
    CALIBRATION_RECORD {
        string recordId PK
        string sensorId
        datetime calibrationDate
        string previousInformation
        string newInformation
        string status
    }
```

### Data and implementation boundaries

- Firebase Authentication is the identity and credential authority. Database
  access must not be used to bypass authentication.
- Local mock repositories currently hold prototype state in app memory; it may
  reset when the application restarts.
- The future RTDB adapter must use authenticated, user-scoped access and
  restrictive Realtime Database security rules. No database rules or RTDB
  integration are delivered by this prototype.
- Sensor IDs are defined in app code: `temperature`, `pressure`,
  `methane_outside`, `methane_inside`, and `digester_level`. Equipment IDs are
  `solenoid_valve` and `mixing_motor`.
- Thresholds are blank by default and do not evaluate readings or generate
  alerts. Notification preferences do not currently trigger in-app alerts or
  configure push delivery.
- Calibration history is an empty future-facing section. Calibration formulas,
  reference values, procedures, and correction algorithms remain undefined.

## Main interaction flows

### Authentication

1. Firebase Authentication creates and verifies email/password credentials.
2. Registration sets the Auth display name; profile and sensor/settings data
   are not written to a database.
3. Successful sign-in opens `AppShell`; sign-out returns to the login screen.
4. Password reset uses Firebase Auth action links and opens
   `ResetPasswordScreen`.

### Monitoring and reporting

1. Home and History obtain readings through `SensorHistoryRepository`.
2. `LocalMockSensorHistoryRepository` supplies demo readings and equipment
   events, explicitly labeled as mock data in the UI.
3. History passes the selected readings to the report generator.
4. The resulting PDF is previewed, printed, or shared on the device.

### Future database integration

Implement and test an authenticated Realtime Database adapter behind the
existing repository interfaces before switching away from local mock
implementations. Define the wire format, data ownership, security rules, and
error behavior before enabling synchronization or describing data as remote.
