# api_client.api.StudentsApi

## Load the API package
```dart
import 'package:api_client/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createStudent**](StudentsApi.md#createstudent) | **POST** /api/v1/institutions/{iid}/students | 
[**deactivateStudent**](StudentsApi.md#deactivatestudent) | **DELETE** /api/v1/institutions/{iid}/students/{sid} | 
[**getStudent**](StudentsApi.md#getstudent) | **GET** /api/v1/institutions/{iid}/students/{sid} | 
[**listStudentEnrollments**](StudentsApi.md#liststudentenrollments) | **GET** /api/v1/institutions/{iid}/students/{sid}/enrollments | 
[**listStudents**](StudentsApi.md#liststudents) | **GET** /api/v1/institutions/{iid}/students | 
[**moveStudentClass**](StudentsApi.md#movestudentclass) | **POST** /api/v1/institutions/{iid}/students/{sid}/move-class | 
[**replaceBaseline**](StudentsApi.md#replacebaseline) | **POST** /api/v1/institutions/{iid}/students/{sid}/baseline | 
[**updateStudent**](StudentsApi.md#updatestudent) | **PUT** /api/v1/institutions/{iid}/students/{sid} | 


# **createStudent**
> StudentResponse createStudent(iid, studentRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getStudentsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final StudentRequest studentRequest = ; // StudentRequest | 

try {
    final response = api.createStudent(iid, studentRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling StudentsApi->createStudent: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **studentRequest** | [**StudentRequest**](StudentRequest.md)|  | 

### Return type

[**StudentResponse**](StudentResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deactivateStudent**
> deactivateStudent(iid, sid)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getStudentsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String sid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.deactivateStudent(iid, sid);
} catch on DioException (e) {
    print('Exception when calling StudentsApi->deactivateStudent: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **sid** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getStudent**
> StudentResponse getStudent(iid, sid)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getStudentsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String sid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.getStudent(iid, sid);
    print(response);
} catch on DioException (e) {
    print('Exception when calling StudentsApi->getStudent: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **sid** | **String**|  | 

### Return type

[**StudentResponse**](StudentResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listStudentEnrollments**
> BuiltList<EnrollmentResponse> listStudentEnrollments(iid, sid)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getStudentsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String sid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.listStudentEnrollments(iid, sid);
    print(response);
} catch on DioException (e) {
    print('Exception when calling StudentsApi->listStudentEnrollments: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **sid** | **String**|  | 

### Return type

[**BuiltList&lt;EnrollmentResponse&gt;**](EnrollmentResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listStudents**
> BuiltList<StudentResponse> listStudents(iid, classId, active)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getStudentsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String classId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final bool active = true; // bool | 

try {
    final response = api.listStudents(iid, classId, active);
    print(response);
} catch on DioException (e) {
    print('Exception when calling StudentsApi->listStudents: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **classId** | **String**|  | [optional] 
 **active** | **bool**|  | [optional] [default to true]

### Return type

[**BuiltList&lt;StudentResponse&gt;**](StudentResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moveStudentClass**
> StudentResponse moveStudentClass(iid, sid, moveRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getStudentsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String sid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final MoveRequest moveRequest = ; // MoveRequest | 

try {
    final response = api.moveStudentClass(iid, sid, moveRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling StudentsApi->moveStudentClass: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **sid** | **String**|  | 
 **moveRequest** | [**MoveRequest**](MoveRequest.md)|  | 

### Return type

[**StudentResponse**](StudentResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **replaceBaseline**
> BaselineResponse replaceBaseline(iid, sid, baselineRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getStudentsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String sid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final BaselineRequest baselineRequest = ; // BaselineRequest | 

try {
    final response = api.replaceBaseline(iid, sid, baselineRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling StudentsApi->replaceBaseline: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **sid** | **String**|  | 
 **baselineRequest** | [**BaselineRequest**](BaselineRequest.md)|  | 

### Return type

[**BaselineResponse**](BaselineResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateStudent**
> StudentResponse updateStudent(iid, sid, studentRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getStudentsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String sid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final StudentRequest studentRequest = ; // StudentRequest | 

try {
    final response = api.updateStudent(iid, sid, studentRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling StudentsApi->updateStudent: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **sid** | **String**|  | 
 **studentRequest** | [**StudentRequest**](StudentRequest.md)|  | 

### Return type

[**StudentResponse**](StudentResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

