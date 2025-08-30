# FoodSwipe Website 🤤

This is the official website for the FoodSwipe app, providing terms of service and a feedback submission system.

## Features

- **Landing Page**: Clean introduction to FoodSwipe
- **Terms of Service**: Comprehensive legal terms
- **Feedback Form**: Users can submit:
  - Menu recommendations
  - Feature requests
  - Bug reports
  - General feedback

## How to Open

1. **Local Development**: 
   - Open `index.html` directly in a web browser
   - Or use a local server: `python -m http.server 8000`

2. **From the App**:
   - Go to Settings in the FoodSwipe app
   - Click "Terms of Service" or "User Voice"

## Feedback Storage

Currently, feedback is stored in browser localStorage for demo purposes. In production, this should be connected to a backend service.

To view submitted feedback in the browser console:
```javascript
getFeedback()
```

## Structure

- `index.html` - Main website with all sections
- `styles.css` - Clean, minimal styling matching app aesthetic  
- `script.js` - Form handling and smooth scrolling

## Deployment

When ready to deploy:
1. Update the URLs in the app's `settings_screen.dart`
2. Deploy to a web hosting service
3. Consider adding a backend for feedback submission

## Design Philosophy

The website follows the same minimalistic approach as the app:
- Clean typography
- Warm color palette (orange/peach)
- Simple, focused user experience
- Mobile-responsive design