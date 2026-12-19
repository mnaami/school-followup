# api_client.api.InstitutionsApi

## Load the API package
```dart
import 'package:api_client/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createInstitution**](InstitutionsApi.md#createinstitution) | **POST** /api/v1/institutions | 
[**getInstitution**](InstitutionsApi.md#getinstitution) | **GET** /api/v1/institutions/{iid} | 
[**listInstitutions**](InstitutionsApi.md#listinstitutions) | **GET** /api/v1/institutions | 
[**updateInstitution**](InstitutionsApi.md#updateinstitution) | **PUT** /api/v1/institutions/{iid} | 


# **createInstitution**
> InstitutionResponse createInstitution(institutionRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getInstitutionsApi();
final InstitutionRequest institutionRequest = ; // InstitutionRequest | 

try {
    final response = api.createInstitution(institutionRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling InstitutionsApi->createInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionRequest** | [**InstitutionRequest**](InstitutionRequest.md)|  | 

### Return type

[**InstitutionResponse**](InstitutionResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getInstitution**
> InstitutionResponse getInstitution(iid)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getInstitutionsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.getInstitution(iid);
    print(response);
} catch on DioException (e) {
    print('Exception when calling InstitutionsApi->getInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 

### Return type

[**InstitutionResponse**](InstitutionResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listInstitutions**
> BuiltList<InstitutionSummary> listInstitutions()



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getInstitutionsApi();

try {
    final response = api.listInstitutions();
    print(response);
} catch on DioException (e) {
    print('Exception when calling InstitutionsApi->listInstitutions: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**BuiltList&lt;InstitutionSummary&gt;**](InstitutionSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateInstitution**
> InstitutionResponse updateInstitution(iid, institutionRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getInstitutionsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final InstitutionRequest institutionRequest = ; // InstitutionRequest | 

try {
    final response = api.updateInstitution(iid, institutionRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling InstitutionsApi->updateInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **institutionRequest** | [**InstitutionRequest**](InstitutionRequest.md)|  | 

### Return type

[**InstitutionResponse**](InstitutionResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

