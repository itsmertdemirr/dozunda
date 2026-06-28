# Privacy

Dozunda is an offline-first portfolio application.

- Medication plans and dose records remain on the device.
- Local application data is stored in an encrypted SQLCipher database.
- The database key is stored with the platform secure-storage mechanism.
- The project does not include advertising, analytics, cloud sync, or third-party health-platform integration.
- Users can export their data to a JSON backup file, restore from a selected JSON backup, and save dose history as CSV.
- Backup files are only written to locations explicitly selected by the user.
- Users can permanently delete medication and dose data from the settings screen.

A production release must publish a privacy policy that reflects the final distribution build and all services added by the publisher.
