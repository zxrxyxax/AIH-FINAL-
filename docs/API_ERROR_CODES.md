# API Error Codes Documentation

This document describes all the error codes that can be returned by the ConnectReader Backend API, their meanings, and how to handle them.

## Overview

The API uses standard HTTP status codes and provides detailed error information in JSON format. All error responses include:

- `error.type`: The type of error that occurred
- `error.message`: A human-readable error message
- `error.status_code`: The HTTP status code
- `error.timestamp`: When the error occurred
- `error.request_id`: A unique identifier for the request (for debugging)
- `error.details`: Additional details about the error

## HTTP Status Codes

### 2xx Success
- **200 OK**: Request completed successfully
- **201 Created**: Resource created successfully

### 4xx Client Errors

#### 400 Bad Request
- **Cause**: Invalid request data, malformed JSON, missing required fields
- **Example**: Invalid API key format, missing required parameters
- **Action**: Check request format and required fields

#### 403 Forbidden
- **Cause**: Insufficient permissions, API key issues
- **Example**: Invalid or expired API key, content blocked by safety filters
- **Action**: Verify API key and permissions

#### 404 Not Found
- **Cause**: Requested resource doesn't exist
- **Example**: Collection ID not found, file not found
- **Action**: Verify the resource exists and the ID is correct

#### 408 Request Timeout
- **Cause**: Request took longer than 150 seconds to complete
- **Example**: Large document processing, slow network
- **Action**: 
  - For large documents, try processing smaller batches
  - Check network connectivity
  - Retry the request
- **Backend Behavior**: 
  - Request is automatically cancelled and resources are freed
  - Server remains responsive to other requests
  - No memory leaks or blocking operations

#### 422 Unprocessable Entity
- **Cause**: Request validation failed
- **Example**: Invalid JSON format, wrong data types
- **Action**: Check request data format and validation rules

#### 429 Too Many Requests
- **Cause**: Rate limit exceeded
- **Example**: Too many requests to Gemini API, quota exceeded
- **Action**: 
  - Wait before making new requests
  - Implement exponential backoff
  - Check API quotas and limits

### 5xx Server Errors

#### 500 Internal Server Error
- **Cause**: Unexpected server error
- **Example**: Unhandled exception, system error
- **Action**: 
  - Check server logs
  - Contact support if persistent
  - Retry the request

#### 502 Bad Gateway
- **Cause**: External service error (Gemini API)
- **Example**: Gemini API unavailable, service degradation
- **Action**: 
  - Retry the request
  - Check Gemini API status
  - Contact support if persistent

#### 503 Service Unavailable
- **Cause**: Network connectivity issues, service temporarily unavailable
- **Example**: No internet connection, DNS resolution failure
- **Action**: 
  - Check network connectivity
  - Verify internet connection
  - Retry the request

## Custom Error Types

### TimeoutError
- **Status Code**: 408
- **Cause**: Operation exceeded 150-second timeout
- **Common Scenarios**:
  - Large document processing
  - Slow network connections
  - High system load
- **Handling**: Implement retry logic with exponential backoff

### RateLimitError
- **Status Code**: 429
- **Cause**: API rate limits exceeded
- **Common Scenarios**:
  - Too many requests to Gemini API
  - Quota exceeded
  - Rate limiting by external services
- **Handling**: Implement rate limiting and exponential backoff

### NetworkError
- **Status Code**: 503
- **Cause**: Network connectivity issues
- **Common Scenarios**:
  - No internet connection
  - DNS resolution failure
  - Network timeouts
- **Handling**: Check network connectivity and retry

### GeminiAPIError
- **Status Code**: 502
- **Cause**: Issues with Google Gemini API
- **Common Scenarios**:
  - API service degradation
  - Authentication issues
  - Content policy violations
- **Handling**: Check Gemini API status and retry

### ValidationError
- **Status Code**: 400
- **Cause**: Invalid input data
- **Common Scenarios**:
  - Invalid API key format
  - Missing required fields
  - Invalid data types
- **Handling**: Validate input data before sending

### ResourceNotFoundError
- **Status Code**: 404
- **Cause**: Requested resource doesn't exist
- **Common Scenarios**:
  - Collection ID not found
  - File not found
  - Session not found
- **Handling**: Verify resource exists and ID is correct

## Error Response Examples

### Timeout Error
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

### Rate Limit Error
```json
{
  "error": {
    "type": "RateLimitError",
    "message": "Gemini API rate limit exceeded: quota_exceeded",
    "status_code": 429,
    "timestamp": 1703123456.789,
    "request_id": "req_12345678-1234-1234-1234-123456789abc",
    "details": "API rate limit exceeded. Please wait before retrying."
  }
}
```

### Network Error
```json
{
  "error": {
    "type": "NetworkError",
    "message": "Network connection error: Connection timeout",
    "status_code": 503,
    "timestamp": 1703123456.789,
    "request_id": "req_12345678-1234-1234-1234-123456789abc",
    "details": "Network connectivity issue. Please check your connection."
  }
}
```

### Validation Error
```json
{
  "error": {
    "type": "ValidationError",
    "message": "Request validation failed",
    "status_code": 422,
    "timestamp": 1703123456.789,
    "request_id": "req_12345678-1234-1234-1234-123456789abc",
    "details": "Invalid request data format",
    "validation_errors": [
      {
        "loc": ["body", "collection_id"],
        "msg": "field required",
        "type": "value_error.missing"
      }
    ]
  }
}
```

## Best Practices for Error Handling

### 1. Implement Retry Logic
```python
import time
import requests
from requests.exceptions import RequestException

def make_api_request_with_retry(url, max_retries=3, backoff_factor=2):
    for attempt in range(max_retries):
        try:
            response = requests.get(url, timeout=150)
            response.raise_for_status()
            return response.json()
        except RequestException as e:
            if attempt == max_retries - 1:
                raise
            wait_time = backoff_factor ** attempt
            time.sleep(wait_time)
```

### 2. Handle Specific Error Types
```python
import requests

def handle_api_response(response):
    if response.status_code == 408:
        # Handle timeout
        print("Request timed out, retrying...")
        return retry_request()
    elif response.status_code == 429:
        # Handle rate limit
        print("Rate limit exceeded, waiting...")
        time.sleep(60)  # Wait 1 minute
        return retry_request()
    elif response.status_code == 503:
        # Handle network error
        print("Network error, checking connectivity...")
        return check_network_and_retry()
    else:
        response.raise_for_status()
```

### 3. Log Errors for Debugging
```python
import logging

def log_error_response(response, request_id):
    error_data = response.json()
    logging.error(f"API Error [{request_id}]: {error_data['error']['type']} - {error_data['error']['message']}")
    logging.error(f"Status Code: {error_data['error']['status_code']}")
    logging.error(f"Details: {error_data['error']['details']}")
```

### 4. Implement Circuit Breaker Pattern
```python
class CircuitBreaker:
    def __init__(self, failure_threshold=5, recovery_timeout=60):
        self.failure_threshold = failure_threshold
        self.recovery_timeout = recovery_timeout
        self.failure_count = 0
        self.last_failure_time = None
        self.state = "CLOSED"  # CLOSED, OPEN, HALF_OPEN
    
    def call(self, func, *args, **kwargs):
        if self.state == "OPEN":
            if time.time() - self.last_failure_time > self.recovery_timeout:
                self.state = "HALF_OPEN"
            else:
                raise Exception("Circuit breaker is OPEN")
        
        try:
            result = func(*args, **kwargs)
            self.on_success()
            return result
        except Exception as e:
            self.on_failure()
            raise
```

## Monitoring and Alerting

### Key Metrics to Monitor
- **Error Rate**: Percentage of requests that result in errors
- **Timeout Rate**: Percentage of requests that timeout
- **Rate Limit Hits**: Number of 429 responses
- **Network Errors**: Number of 503 responses
- **Response Time**: Average and 95th percentile response times

### Recommended Alerts
- Error rate > 5%
- Timeout rate > 10%
- Rate limit hits > 5 per minute
- Network errors > 3 per minute
- Response time > 120 seconds (95th percentile)

## Improved Timeout Handling

### Resource Management
The backend now properly handles timeouts to prevent freezing:

- **Automatic Task Cancellation**: When a request times out, the associated task is immediately cancelled
- **Resource Cleanup**: All resources are properly freed after timeout
- **Non-Blocking**: Timeout handling doesn't block the event loop or other requests
- **Memory Leak Prevention**: Cancelled tasks are properly cleaned up to prevent memory leaks

### Timeout Behavior
- **150-second timeout** for all API operations
- **Immediate cancellation** of timed-out requests
- **Graceful degradation** - server remains responsive
- **Proper error responses** with 408 status codes

## Troubleshooting Guide

### Common Issues and Solutions

#### 1. Frequent Timeouts (408)
**Symptoms**: Many requests timing out after 150 seconds
**Causes**: Large documents, slow network, high system load
**Solutions**:
- Process documents in smaller batches
- Optimize document size before upload
- Check system resources (CPU, memory)
- Verify network connectivity

#### 2. Rate Limit Exceeded (429)
**Symptoms**: Frequent 429 responses
**Causes**: Too many requests to Gemini API
**Solutions**:
- Implement request queuing
- Add delays between requests
- Check API quotas and limits
- Consider upgrading API plan

#### 3. Network Errors (503)
**Symptoms**: Intermittent 503 responses
**Causes**: Network connectivity issues
**Solutions**:
- Check internet connection
- Verify DNS resolution
- Test connectivity to external services
- Implement network health checks

#### 4. Validation Errors (400/422)
**Symptoms**: Consistent validation failures
**Causes**: Invalid request format
**Solutions**:
- Validate request data before sending
- Check API documentation for required fields
- Verify data types and formats
- Test with minimal valid request

## Support and Contact

For persistent issues or questions about error handling:

1. Check the application logs for detailed error information
2. Use the `request_id` from error responses for debugging
3. Monitor the error patterns and implement appropriate handling
4. Contact the development team with specific error details and request IDs 