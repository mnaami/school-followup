# api_client.api.RatingScaleApi

## Load the API package
```dart
import 'package:api_client/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**archiveRatingLevel**](RatingScaleApi.md#archiveratinglevel) | **DELETE** /api/v1/institutions/{iid}/rating-scale/{id} | 
[**createRatingLevel**](RatingScaleApi.md#createratinglevel) | **POST** /api/v1/institutions/{iid}/rating-scale | 
[**listRatingLevels**](RatingScaleApi.md#listratinglevels) | **GET** /api/v1/institutions/{iid}/rating-scale | 
[**updateRatingLevel**](RatingScaleApi.md#updateratinglevel) | **PUT** /api/v1/institutions/{iid}/rating-scale/{id} | 


# **archiveRatingLevel**
> archiveRatingLevel(iid, id)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getRatingScaleApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.archiveRatingLevel(iid, id);
} catch on DioException (e) {
    print('Exception when calling RatingScaleApi->archiveRatingLevel: $e\n');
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

# **createRatingLevel**
> RatingLevelResponse createRatingLevel(iid, ratingLevelRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getRatingScaleApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final RatingLevelRequest ratingLevelRequest = ; // RatingLevelRequest | 

try {
    final response = api.createRatingLevel(iid, ratingLevelRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling RatingScaleApi->createRatingLevel: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **ratingLevelRequest** | [**RatingLevelRequest**](RatingLevelRequest.md)|  | 

### Return type

[**RatingLevelResponse**](RatingLevelResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listRatingLevels**
> BuiltList<RatingLevelResponse> listRatingLevels(iid, archived)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getRatingScaleApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final bool archived = true; // bool | 

try {
    final response = api.listRatingLevels(iid, archived);
    print(response);
} catch on DioException (e) {
    print('Exception when calling RatingScaleApi->listRatingLevels: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **archived** | **bool**|  | [optional] [default to false]

### Return type

[**BuiltList&lt;RatingLevelResponse&gt;**](RatingLevelResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateRatingLevel**
> RatingLevelResponse updateRatingLevel(iid, id, ratingLevelRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getRatingScaleApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final RatingLevelRequest ratingLevelRequest = ; // RatingLevelRequest | 

try {
    final response = api.updateRatingLevel(iid, id, ratingLevelRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling RatingScaleApi->updateRatingLevel: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **id** | **String**|  | 
 **ratingLevelRequest** | [**RatingLevelRequest**](RatingLevelRequest.md)|  | 

### Return type

[**RatingLevelResponse**](RatingLevelResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

