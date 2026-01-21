# Launch Arguments Sample

Sample project demonstrating runtime configuration via launch arguments in iOS.

## Setup

1. Edit Scheme (Product > Scheme > Edit Scheme)
2. Run > Arguments tab
3. Add arguments under "Arguments Passed On Launch":

```
-useMockData
-enableDebugLogging
-disableAnimations
```

## Available Arguments

### Boolean Flags
- `-useMockData` - Use mock data instead of network calls
- `-disableAnimations` - Disable UIView animations for testing
- `-skipOnboarding` - Skip onboarding flow
- `-resetUserDefaults` - Clear UserDefaults on launch

### Debug (DEBUG builds only)
- `-enableDebugLogging` - Enable debug logging

### String Values
- `-apiBaseURL <url>` - Override default API base URL
- `-mockUserID <id>` - Set mock user ID for testing

## Usage

### In Code

```swift
if AppConfiguration.shared.useMockData {
    // Use mock data
}
```

### In UI Tests

```swift
let app = XCUIApplication()
app.launchArguments = [
    "-useMockData",
    "-disableAnimations"
]
app.launch()
```

## Architecture

- `AppConfiguration` - Singleton that reads launch arguments
- `DataServiceFactory` - Creates appropriate service based on configuration
- `DataServiceProtocol` - Protocol for data fetching
  - `NetworkDataService` - Production network service
  - `MockDataService` - Testing mock service

## Notes

Launch arguments are visible to anyone with device access. Do not use for secrets or API keys. Use Keychain for sensitive data.

For environment-specific configuration (dev/staging/prod), use build configurations instead.
