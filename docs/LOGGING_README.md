# API Logging System Documentation

## Overview

This backend now includes a comprehensive API logging system that captures detailed information about all requests, responses, and performance metrics. The logging system is designed to provide full visibility into API usage, performance, and debugging information.

## Features

### 1. Automatic Request/Response Logging
- **Request Details**: Method, URL, headers, query parameters, form data, JSON payloads
- **Response Details**: Status codes, response data, processing times
- **Error Tracking**: Full error details with stack traces
- **Performance Metrics**: Request processing times and operation-specific metrics

### 2. Structured Logging
- **JSON Format**: All logs are structured in JSON format for easy parsing
- **Request IDs**: Each request gets a unique ID for correlation
- **Timestamps**: Precise timestamps for all events
- **Operation Tracking**: Specific operation names for different API functions

### 3. Multiple Log Files
- **`logs/api.log`**: API-specific logs (requests, responses, performance)
- **`logs/all.log`**: All application logs including debug information
- **`logs/errors.log`**: Error logs with full stack traces

## Log Structure

### Request Logs
```json
{
  "request_id": "uuid-string",
  "method": "POST",
  "url": "http://localhost:8000/chat/sessions",
  "path": "/chat/sessions",
  "query_params": {},
  "headers": {...},
  "client_ip": "127.0.0.1",
  "user_agent": "...",
  "timestamp": "2024-01-01T12:00:00.000Z",
  "form_data": {...},
  "content_type": "multipart_form_data"
}
```

### Response Logs
```json
{
  "request_id": "uuid-string",
  "status_code": 200,
  "processing_time_ms": 1250.5,
  "timestamp": "2024-01-01T12:00:01.250Z",
  "response_type": "json",
  "response_data": {...}
}
```

### Performance Logs
```json
{
  "request_id": "uuid-string",
  "operation": "chat_message_complete",
  "duration_ms": 1250.5,
  "timestamp": "2024-01-01T12:00:01.250Z",
  "session_id": "session-123",
  "response_length": 1500
}
```

### Error Logs
```json
{
  "request_id": "uuid-string",
  "error_type": "HTTPException",
  "error_message": "Invalid input data",
  "status_code": 400,
  "timestamp": "2024-01-01T12:00:00.000Z",
  "traceback": "..."
}
```

## Logged Operations

### Core API Endpoints
- **Collection Building**: `build_collection_start`, `build_collection_complete`
- **Query Operations**: `query_start`, `query_complete`
- **Snippet Search**: `snippet_search_start`, `snippet_search_complete`

### Service Endpoints

#### Chat Service
- **Session Management**: `chat_session_create_start`, `chat_session_create_complete`
- **Message Processing**: `chat_message_start`, `chat_message_complete`

#### Insights Service
- **Insights Generation**: `insights_generation_start`, `insights_generation_complete`
- **Quick Insights**: `quick_insights_generation_start`, `quick_insights_generation_complete`

#### Podcast Service
- **Podcast Generation**: `podcast_generation_start`, `podcast_generation_complete`
- **Text-based Generation**: `podcast_text_generation_start`, `podcast_text_generation_complete`

#### Relevance Service
- **Single Analysis**: `single_relevance_analysis_start`, `single_relevance_analysis_complete`
- **Multiple Analysis**: `multiple_relevance_analysis_start`, `multiple_relevance_analysis_complete`
- **Connection Explanation**: `connection_explanation_start`, `connection_explanation_complete`

#### Collection Summary Service
- **Summary Generation**: `collection_summary_generation_start`, `collection_summary_generation_complete`

## Monitoring and Analysis

### Real-time Monitoring
```bash
# Watch API logs in real-time
tail -f logs/api.log

# Watch all logs
tail -f logs/all.log

# Watch error logs
tail -f logs/errors.log
```

### Log Analysis Examples

#### Find Slow Requests (>5 seconds)
```bash
grep "processing_time_ms" logs/api.log | jq 'select(.processing_time_ms > 5000)'
```

#### Find Error Patterns
```bash
grep "ERROR" logs/errors.log | jq '.error_type' | sort | uniq -c
```

#### Track Request Volume by Endpoint
```bash
grep "REQUEST" logs/api.log | jq '.path' | sort | uniq -c
```

#### Monitor Performance by Operation
```bash
grep "PERFORMANCE" logs/api.log | jq 'select(.operation | contains("complete")) | {operation: .operation, duration_ms: .duration_ms}'
```

### Performance Metrics

The logging system captures various performance metrics:

- **Request Processing Time**: Total time from request to response
- **Operation Duration**: Time for specific operations within requests
- **Response Sizes**: Length of responses and generated content
- **Error Rates**: Frequency and types of errors
- **Resource Usage**: File counts, document counts, etc.

## Configuration

### Log Levels
- **DEBUG**: Detailed debug information
- **INFO**: General information (default for API logs)
- **ERROR**: Error conditions and exceptions

### Log Rotation
Logs are written to files and can be rotated using standard log rotation tools:

```bash
# Example logrotate configuration
/path/to/logs/*.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    create 644 www-data www-data
}
```

### Sensitive Data Protection
The logging system automatically sanitizes sensitive information:
- Passwords
- API keys
- Tokens
- Authorization headers

### Debug Mode
To enable debug logging, modify the logging configuration in `core/logging_config.py`:

```python
# Set to DEBUG for more verbose logging
api_logger.setLevel(logging.DEBUG)
```

## Integration with Monitoring Tools

The structured JSON logs can be easily integrated with monitoring tools:

- **ELK Stack**: Elasticsearch, Logstash, Kibana
- **Grafana**: For metrics visualization
- **Prometheus**: For metrics collection
- **Splunk**: For log analysis

Example log forwarding to external systems:

```python
# Add custom log handlers for external systems
import logging.handlers

# Syslog handler
syslog_handler = logging.handlers.SysLogHandler()
api_logger.addHandler(syslog_handler)

# HTTP handler for external logging service
http_handler = logging.handlers.HTTPHandler('logs.example.com', '/api/logs')
api_logger.addHandler(http_handler)
```
