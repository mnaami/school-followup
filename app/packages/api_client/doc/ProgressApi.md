# api_client.api.ProgressApi

## Load the API package
```dart
import 'package:api_client/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getStudentHistory**](ProgressApi.md#getstudenthistory) | **GET** /api/v1/institutions/{iid}/students/{sid}/history | 
[**getStudentProgress**](ProgressApi.md#getstudentprogress) | **GET** /api/v1/institutions/{iid}/students/{sid}/progress | 


# **getStudentHistory**
> HistoryResponse getStudentHistory(iid, sid, from, to)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getProgressApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String sid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String from = from_example; // String | 
final String to = to_example; // String | 

try {
    final response = api.getStudentHistory(iid, sid, from, to);
    print(response);
} catch on DioException (e) {
    print('Exception when calling ProgressApi->getStudentHistory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **sid** | **String**|  | 
 **from** | **String**|  | [optional] 
 **to** | **String**|  | [optional] 

### Return type

[**HistoryResponse**](HistoryResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getStudentProgress**
> ProgressResponse getStudentProgress(iid, sid)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getProgressApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String sid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.getStudentProgress(iid, sid);
    print(response);
} catch on DioException (e) {
    print('Exception when calling ProgressApi->getStudentProgress: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **sid** | **String**|  | 

### Return type

[**ProgressResponse**](ProgressResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

