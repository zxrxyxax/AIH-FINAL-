# Frontend Error Handling Documentation

This document describes the comprehensive error handling system implemented in the Weave frontend.

## Overview

The frontend now includes a robust error handling system that:

- **Automatically detects** different types of errors from the backend
- **Shows user-friendly toast messages** with appropriate styling and duration
- **Maps backend error codes** to meaningful user messages
- **Provides operation-specific** error messages for different API calls
- **Handles timeouts** with 150-second limits
- **Manages rate limiting** and network connectivity issues

## Error Types Handled

### 1. Timeout Errors (408)
- **Cause**: Operations taking longer than 150 seconds
- **User Message**: "The operation took too long to complete. Please try again or check your connection."
- **Duration**: 8 seconds
- **Variant**: Destructive (red)

### 2. Rate Limit Errors (429)
- **Cause**: Too many requests to Gemini API or other services
- **User Message**: "Too many requests. Please wait a moment before trying again."
- **Duration**: 6 seconds
- **Variant**: Destructive (red)

### 3. Network Errors (503)
- **Cause**: Network connectivity issues, DNS failures
- **User Message**: "Unable to connect to the server. Please check your internet connection."
- **Duration**: 8 seconds
- **Variant**: Destructive (red)

### 4. Gemini API Errors (502)
- **Cause**: Issues with Google Gemini AI service
- **User Message**: "The AI service is temporarily unavailable. Please try again later."
- **Duration**: 6 seconds
- **Variant**: Destructive (red)

### 5. Validation Errors (400/422)
- **Cause**: Invalid input data, malformed requests
- **User Message**: "Please check your input and try again."
- **Duration**: 5 seconds
- **Variant**: Destructive (red)

### 6. Resource Not Found (404)
- **Cause**: Requested resources don't exist
- **User Message**: "The requested resource could not be found."
- **Duration**: 5 seconds
- **Variant**: Destructive (red)

## Operation-Specific Error Messages

The system provides tailored error messages for different operations:

### Build Collection
- **Timeout**: "Document processing is taking longer than expected. This may happen with large files. Please try again."
- **Network**: "Unable to upload documents. Please check your internet connection and try again."

### Search Operations
- **Timeout**: "Search is taking longer than expected. Please try a more specific query."
- **Rate Limit**: "Too many searches. Please wait a moment before searching again."

### AI Features (Insights, Podcasts, Summaries)
- **Timeout**: "Generation is taking longer than expected. Please try again."
- **AI Service**: "The AI service is temporarily unavailable. Please try again later."

## Implementation Details

### Error Handler (`lib/error-handler.ts`)

The main error handling logic is centralized in `lib/error-handler.ts`:

```typescript
// Show error toast with appropriate configuration
export function showErrorToast(
  error: ApiError | Error | string,
  operation?: string
): void

// Enhanced fetch wrapper with error handling
export async function fetchWithErrorHandling(
  url: string,
  options: RequestInit = {},
  operation?: string
): Promise<Response>
```

### API Integration (`lib/api.ts`)

All API calls now use the enhanced error handling:

```typescript
// Before
const res = await fetch(`${API_BASE}/collections/build`, {
  method: "POST",
  body: fd,
});
if (!res.ok) throw new Error(await res.text());

// After
const res = await fetchWithErrorHandling(`${API_BASE}/collections/build`, {
  method: "POST",
  body: fd,
}, "buildCollection");
```

### Toast System

The system uses the existing toast infrastructure with enhanced styling:

- **Destructive variant**: Red background for errors
- **Configurable duration**: Different timeouts for different error types
- **Rich content**: Title and description for better UX

## Usage Examples

### 1. Automatic Error Handling

Most errors are handled automatically by the API layer:

```typescript
// This will automatically show appropriate error toasts
try {
  const result = await buildCollection(files);
  // Success handling
} catch (error) {
  // Error is already handled by the API layer
  console.error("Build failed:", error);
}
```

### 2. Manual Error Handling

For custom error handling:

```typescript
import { showErrorToast } from "@/lib/error-handler";

try {
  // Custom operation
} catch (error) {
  showErrorToast(error, "customOperation");
}
```

### 3. Testing Error Handling

Use the test page at `/test-errors` to see all error types in action:

```typescript
// Test different error types
showErrorToast("TimeoutError", "buildCollection");
showErrorToast("RateLimitError", "queryTopK");
showErrorToast("NetworkError", "generateInsights");
```

## Error Response Format

The backend returns errors in this format:

```json
{
  "error": {
    "type": "TimeoutError",
    "message": "Request timed out after 150 seconds",
    "status_code": 408,
    "timestamp": 1703123456.789,
    "request_id": "req_12345678-1234-1234-1234-123456789abc",
    "details": "The operation timed out. Please try again."
  }
}
```

## Configuration

### Error Message Customization

Error messages can be customized in `lib/error-handler.ts`:

```typescript
const ERROR_MESSAGES: Record<string, ErrorToastConfig> = {
  "TimeoutError": {
    title: "Request Timeout",
    description: "Custom timeout message...",
    variant: "destructive",
    duration: 8000
  }
}
```

### Operation-Specific Messages

Add operation-specific messages:

```typescript
const OPERATION_ERROR_MESSAGES: Record<string, Record<string, ErrorToastConfig>> = {
  "customOperation": {
    "TimeoutError": {
      title: "Custom Timeout",
      description: "Custom operation timeout message...",
      variant: "destructive",
      duration: 10000
    }
  }
}
```

## Best Practices

### 1. Use Operation Names

Always specify the operation name for better error messages:

```typescript
// Good
await fetchWithErrorHandling(url, options, "buildCollection");

// Avoid
await fetchWithErrorHandling(url, options);
```

### 2. Handle Errors Gracefully

Let the API layer handle most errors automatically:

```typescript
// Good - let API layer handle errors
try {
  const result = await apiCall();
  // Handle success
} catch (error) {
  // Error already shown to user, just log for debugging
  console.error("Operation failed:", error);
}

// Avoid - manual error handling unless needed
try {
  const result = await apiCall();
} catch (error) {
  showToast("error", "Failed", error.message); // Redundant
}
```

### 3. Test Error Scenarios

Use the test page to verify error handling:

1. Navigate to `/test-errors`
2. Click different error test buttons
3. Verify toast messages appear correctly
4. Check that messages are user-friendly

## Monitoring and Debugging

### Error Logging

Errors are logged to the console for debugging:

```typescript
// In API functions
console.error("Build error:", e);
console.error("Search error:", e);
```

### Request IDs

Backend errors include request IDs for debugging:

```typescript
// Error response includes request_id
{
  "error": {
    "request_id": "req_12345678-1234-1234-1234-123456789abc"
  }
}
```

### Network Tab

Check the browser's Network tab to see:
- Request timeouts
- HTTP status codes
- Response bodies with error details

## Troubleshooting

### Common Issues

1. **Toasts not appearing**
   - Check that `Toaster` component is mounted
   - Verify toast imports are correct
   - Check browser console for errors

2. **Generic error messages**
   - Ensure operation name is specified
   - Check that error type is recognized
   - Verify backend error format

3. **Timeout issues**
   - Check network connectivity
   - Verify backend timeout settings
   - Consider reducing request complexity

### Debug Mode

Enable debug mode to see more error details:

```typescript
// In development, show more error details
if (process.env.NODE_ENV === 'development') {
  console.log('Full error details:', error);
}
```

## Future Enhancements

### Planned Features

1. **Retry Logic**: Automatic retry for transient errors
2. **Error Analytics**: Track error patterns and frequencies
3. **User Preferences**: Allow users to customize error message duration
4. **Offline Support**: Better handling of network disconnections
5. **Error Recovery**: Suggest actions to resolve common errors

### Contributing

To add new error types or modify existing ones:

1. Update `ERROR_MESSAGES` in `lib/error-handler.ts`
2. Add operation-specific messages if needed
3. Test with the error test page
4. Update this documentation

## Conclusion

The new error handling system provides a much better user experience by:

- **Reducing user confusion** with clear, actionable error messages
- **Providing context** about what went wrong and how to fix it
- **Maintaining consistency** across all API operations
- **Supporting debugging** with detailed error information
- **Handling edge cases** like timeouts and network issues gracefully

This system ensures that users always understand what's happening and what they can do to resolve issues. 