# api_client.api.SessionsApi

## Load the API package
```dart
import 'package:api_client/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteSession**](SessionsApi.md#deletesession) | **DELETE** /api/v1/institutions/{iid}/sessions/{id} | 
[**getSession**](SessionsApi.md#getsession) | **GET** /api/v1/institutions/{iid}/sessions/{id} | 
[**listSessions**](SessionsApi.md#listsessions) | **GET** /api/v1/institutions/{iid}/sessions | 
[**putSession**](SessionsApi.md#putsession) | **PUT** /api/v1/institutions/{iid}/sessions/{id} | 


# **deleteSession**
> deleteSession(iid, id)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getSessionsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.deleteSession(iid, id);
} catch on DioException (e) {
    print('Exception when calling SessionsApi->deleteSession: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getSession**
> SessionResponse getSession(iid, id)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getSessionsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.getSession(iid, id);
    print(response);
} catch on DioException (e) {
    print('Exception when calling SessionsApi->getSession: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **id** | **String**|  | 

### Return type

[**SessionResponse**](SessionResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listSessions**
> BuiltList<SessionSummaryResponse> listSessions(iid, classId, from, to)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getSessionsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String classId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String from = from_example; // String | 
final String to = to_example; // String | 

try {
    final response = api.listSessions(iid, classId, from, to);
    print(response);
} catch on DioException (e) {
    print('Exception when calling SessionsApi->listSessions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **classId** | **String**|  | [optional] 
 **from** | **String**|  | [optional] 
 **to** | **String**|  | [optional] 

### Return type

[**BuiltList&lt;SessionSummaryResponse&gt;**](SessionSummaryResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putSession**
> SessionResponse putSession(iid, id, sessionCommand)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getSessionsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final SessionCommand sessionCommand = ; // SessionCommand | 

try {
    final response = api.putSession(iid, id, sessionCommand);
    print(response);
} catch on DioException (e) {
    print('Exception when calling SessionsApi->putSession: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **id** | **String**|  | 
 **sessionCommand** | [**SessionCommand**](SessionCommand.md)|  | 

### Return type

[**SessionResponse**](SessionResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

