# VitalVice - Habits and Wellness Tracking App

A Flutter Android application that helps users track vices (alcohol, nicotine, marijuana, etc.) and understand their correlation with health metrics through Health Connect integration and AI-powered insights.

## Features

### Core Functionality
- **Multi-Vice Tracking**: Track alcohol, nicotine, marijuana, caffeine, and custom vices
- **Health Connect Integration**: Automatic syncing with Google Fit, Fitbit, and other health apps
- **AI-Powered Insights**: Personalized correlations between habits and health metrics
- **Predictive Alerts**: Smart notifications for high-risk craving times
- **Mood & Context Logging**: Track emotional states and social contexts
- **Milestone Tracking**: Celebrate achievements and progress
- **Financial Savings Calculator**: See money saved by reducing consumption

### Technical Features
- **Backend**: Supabase (PostgreSQL, Auth, Real-time, Edge Functions)
- **State Management**: Riverpod
- **Health Data**: Health Connect API via health package
- **Charts**: fl_chart for data visualization
- **Local Storage**: Hive for offline support
- **Push Notifications**: Firebase Cloud Messaging

## Project Structure

```
VitalVice/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/                   # Data models
│   │   ├── vice_log.dart
│   │   ├── health_metric.dart
│   │   └── user_goal.dart
│   ├── services/                 # Business logic
│   │   ├── supabase_service.dart
│   │   └── health_service.dart
│   ├── screens/                  # UI screens
│   │   ├── splash_screen.dart
│   │   ├── onboarding_screen.dart
│   │   ├── auth_screen.dart
│   │   └── dashboard_screen.dart
│   ├── widgets/                  # Reusable widgets
│   └── utils/                    # Utilities
│       └── theme.dart
├── android/                      # Android-specific code
├── assets/                       # Images, fonts, etc.
└── pubspec.yaml                  # Dependencies

```

## Setup Instructions

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Android Studio or VS Code with Flutter extensions
- Supabase account
- Android device or emulator with Android 9+ (API 28+)

### Environment Variables

Create a `.env` file in the project root:

```env
SUPABASE_URL=your_supabase_project_url
SUPABASE_ANON_KEY=your_supabase_anon_key
OPENAI_API_KEY=your_openai_api_key
```

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd VitalVice
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure Android permissions in `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACTIVITY_RECOGNITION" />
<uses-permission android:name="android.permission.health.READ_STEPS" />
<uses-permission android:name="android.permission.health.READ_HEART_RATE" />
<uses-permission android:name="android.permission.health.READ_SLEEP" />
```

4. Run the app:
```bash
flutter run --dart-define=SUPABASE_URL=$SUPABASE_URL --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
```

## Database Schema

### Supabase Tables

#### vice_logs
```sql
CREATE TABLE vice_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users NOT NULL,
  vice_type TEXT NOT NULL,
  quantity NUMERIC NOT NULL,
  unit TEXT NOT NULL,
  notes TEXT,
  mood_before INTEGER,
  mood_after INTEGER,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  location_context TEXT
);
```

#### health_metrics
```sql
CREATE TABLE health_metrics (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users NOT NULL,
  metric_type TEXT NOT NULL,
  value NUMERIC NOT NULL,
  unit TEXT NOT NULL,
  date_from TIMESTAMPTZ NOT NULL,
  date_to TIMESTAMPTZ NOT NULL,
  source TEXT,
  synced_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, metric_type, date_from, source)
);
```

#### user_goals
```sql
CREATE TABLE user_goals (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users NOT NULL,
  goal_type TEXT NOT NULL,
  vice_type TEXT NOT NULL,
  target_quantity NUMERIC,
  target_unit TEXT,
  target_period TEXT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

## AI Integration

### Supabase Edge Function Example

Create `supabase/functions/get-ai-insight/index.ts`:

```typescript
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { OpenAI } from 'https://esm.sh/openai@4.20.1';

serve(async (req) => {
  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_ANON_KEY')!,
    { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
  );
  
  const openai = new OpenAI({ apiKey: Deno.env.get('OPENAI_API_KEY') });
  
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return new Response(JSON.stringify({ error: 'Unauthorized' }), { status: 401 });
  
  // Fetch user data and generate insight
  // ... (implementation details)
  
  return new Response(JSON.stringify({ insight: 'Your personalized insight' }), {
    headers: { 'Content-Type': 'application/json' },
  });
});
```

Deploy:
```bash
supabase functions deploy get-ai-insight
```

## Health Connect Integration

The app uses the `health` package to integrate with Health Connect:

```dart
final health = Health();

// Request permissions
await health.requestAuthorization([
  HealthDataType.STEPS,
  HealthDataType.HEART_RATE,
  HealthDataType.SLEEP_ASLEEP,
]);

// Fetch data
final healthData = await health.getHealthDataFromTypes(
  startDate,
  endDate,
  [HealthDataType.HEART_RATE],
);
```

## Monetization

### Subscription Tiers
- **Free**: 2 vices, manual entry, basic tracking
- **Premium** ($7.99/month): Unlimited vices, Health Connect sync, AI insights
- **Pro** ($14.99/month): All Premium + BACtrack integration, data export, priority support

### In-App Purchases
- One-time reports: $4.99
- Specialized programs: $9.99

## Development Roadmap

### Phase 1 (MVP)
- [x] Project structure and setup
- [x] Authentication flow
- [x] Basic vice logging
- [x] Dashboard UI
- [ ] Health Connect integration
- [ ] Basic AI insights

### Phase 2
- [ ] Advanced data visualization
- [ ] Predictive craving alerts
- [ ] Community features
- [ ] BACtrack integration

### Phase 3
- [ ] iOS version
- [ ] Web dashboard
- [ ] Advanced AI features
- [ ] Monetization implementation

## Contributing

This is a project template. To contribute:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License.

## Support

For questions or support, please open an issue on the GitHub repository.

## Acknowledgments

- Built with Flutter and Supabase
- Health data integration via Health Connect
- AI insights powered by OpenAI
- Inspired by apps like I Am Sober and habit tracking best practices
