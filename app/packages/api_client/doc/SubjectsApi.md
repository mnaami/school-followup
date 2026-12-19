# api_client.api.SubjectsApi

## Load the API package
```dart
import 'package:api_client/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**archiveSubject**](SubjectsApi.md#archivesubject) | **DELETE** /api/v1/institutions/{iid}/subjects/{id} | 
[**createSubject**](SubjectsApi.md#createsubject) | **POST** /api/v1/institutions/{iid}/subjects | 
[**listSubjects**](SubjectsApi.md#listsubjects) | **GET** /api/v1/institutions/{iid}/subjects | 
[**updateSubject**](SubjectsApi.md#updatesubject) | **PUT** /api/v1/institutions/{iid}/subjects/{id} | 


# **archiveSubject**
> archiveSubject(iid, id)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getSubjectsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.archiveSubject(iid, id);
} catch on DioException (e) {
    print('Exception when calling SubjectsApi->archiveSubject: $e\n');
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

# **createSubject**
> SubjectResponse createSubject(iid, subjectCreateRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getSubjectsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final SubjectCreateRequest subjectCreateRequest = ; // SubjectCreateRequest | 

try {
    final response = api.createSubject(iid, subjectCreateRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling SubjectsApi->createSubject: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **subjectCreateRequest** | [**SubjectCreateRequest**](SubjectCreateRequest.md)|  | 

### Return type

[**SubjectResponse**](SubjectResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listSubjects**
> BuiltList<SubjectResponse> listSubjects(iid)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getSubjectsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.listSubjects(iid);
    print(response);
} catch on DioException (e) {
    print('Exception when calling SubjectsApi->listSubjects: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 

### Return type

[**BuiltList&lt;SubjectResponse&gt;**](SubjectResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateSubject**
> SubjectResponse updateSubject(iid, id, subjectUpdateRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getSubjectsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final SubjectUpdateRequest subjectUpdateRequest = ; // SubjectUpdateRequest | 

try {
    final response = api.updateSubject(iid, id, subjectUpdateRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling SubjectsApi->updateSubject: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **id** | **String**|  | 
 **subjectUpdateRequest** | [**SubjectUpdateRequest**](SubjectUpdateRequest.md)|  | 

### Return type

[**SubjectResponse**](SubjectResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

