# api_client.api.ClassesApi

## Load the API package
```dart
import 'package:api_client/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**archiveClass**](ClassesApi.md#archiveclass) | **DELETE** /api/v1/institutions/{iid}/classes/{cid} | 
[**createClass**](ClassesApi.md#createclass) | **POST** /api/v1/institutions/{iid}/classes | 
[**getClass**](ClassesApi.md#getclass) | **GET** /api/v1/institutions/{iid}/classes/{cid} | 
[**getClassOverview**](ClassesApi.md#getclassoverview) | **GET** /api/v1/institutions/{iid}/classes/{cid}/overview | 
[**getSessionTemplate**](ClassesApi.md#getsessiontemplate) | **GET** /api/v1/institutions/{iid}/classes/{cid}/session-template | 
[**listClasses**](ClassesApi.md#listclasses) | **GET** /api/v1/institutions/{iid}/classes | 
[**setClassTeachers**](ClassesApi.md#setclassteachers) | **PUT** /api/v1/institutions/{iid}/classes/{cid}/teachers | 
[**updateClass**](ClassesApi.md#updateclass) | **PUT** /api/v1/institutions/{iid}/classes/{cid} | 


# **archiveClass**
> archiveClass(iid, cid)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getClassesApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String cid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.archiveClass(iid, cid);
} catch on DioException (e) {
    print('Exception when calling ClassesApi->archiveClass: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **cid** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createClass**
> ClassResponse createClass(iid, classRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getClassesApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ClassRequest classRequest = ; // ClassRequest | 

try {
    final response = api.createClass(iid, classRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling ClassesApi->createClass: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **classRequest** | [**ClassRequest**](ClassRequest.md)|  | 

### Return type

[**ClassResponse**](ClassResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getClass**
> ClassResponse getClass(iid, cid)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getClassesApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String cid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.getClass(iid, cid);
    print(response);
} catch on DioException (e) {
    print('Exception when calling ClassesApi->getClass: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **cid** | **String**|  | 

### Return type

[**ClassResponse**](ClassResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getClassOverview**
> BuiltList<OverviewEntry> getClassOverview(iid, cid)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getClassesApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String cid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.getClassOverview(iid, cid);
    print(response);
} catch on DioException (e) {
    print('Exception when calling ClassesApi->getClassOverview: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **cid** | **String**|  | 

### Return type

[**BuiltList&lt;OverviewEntry&gt;**](OverviewEntry.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getSessionTemplate**
> TemplateResponse getSessionTemplate(iid, cid, subject, date)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getClassesApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String cid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String subject = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String date = date_example; // String | 

try {
    final response = api.getSessionTemplate(iid, cid, subject, date);
    print(response);
} catch on DioException (e) {
    print('Exception when calling ClassesApi->getSessionTemplate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **cid** | **String**|  | 
 **subject** | **String**|  | 
 **date** | **String**|  | [optional] 

### Return type

[**TemplateResponse**](TemplateResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listClasses**
> BuiltList<ClassResponse> listClasses(iid, archived)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getClassesApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final bool archived = true; // bool | 

try {
    final response = api.listClasses(iid, archived);
    print(response);
} catch on DioException (e) {
    print('Exception when calling ClassesApi->listClasses: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **archived** | **bool**|  | [optional] [default to false]

### Return type

[**BuiltList&lt;ClassResponse&gt;**](ClassResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setClassTeachers**
> ClassResponse setClassTeachers(iid, cid, teachersRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getClassesApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String cid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final TeachersRequest teachersRequest = ; // TeachersRequest | 

try {
    final response = api.setClassTeachers(iid, cid, teachersRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling ClassesApi->setClassTeachers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **cid** | **String**|  | 
 **teachersRequest** | [**TeachersRequest**](TeachersRequest.md)|  | 

### Return type

[**ClassResponse**](ClassResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateClass**
> ClassResponse updateClass(iid, cid, classRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getClassesApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String cid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ClassRequest classRequest = ; // ClassRequest | 

try {
    final response = api.updateClass(iid, cid, classRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling ClassesApi->updateClass: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **cid** | **String**|  | 
 **classRequest** | [**ClassRequest**](ClassRequest.md)|  | 

### Return type

[**ClassResponse**](ClassResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

