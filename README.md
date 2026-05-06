# Mobile App

Ovo je rucno postavljen Flutter skeleton za customer mobile MVP.

Sta je trenutno spremno:
- login preko broja telefona bez pravog OTP-a
- lista barbera za jedan white-label salon
- detalj barbera sa izborom usluge
- pregled slobodnih termina po datumu
- zakazivanje termina
- `My bookings` sa samo buducim rezervacijama
- `Contact` ekran

Napomena:
- Flutter SDK trenutno nije instaliran u ovom okruzenju, pa platform folderi nisu generisani.
- Kada instaliras Flutter, iz `mobile-app` foldera uradi:

```bash
flutter create .
flutter pub get
flutter run
```

Pre lokalnog pokretanja proveri:
- backend radi na ciljnoj adresi iz `lib/src/core/app_config.dart`
- `APP_SALON_ID` u backend-u je podesena
- public mobile endpoint-i i customer auth endpoint-i su dostupni

Ako zelis da promenis backend adresu ili salon context, pogledaj:
- `lib/src/core/app_config.dart`
