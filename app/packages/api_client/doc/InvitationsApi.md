# api_client.api.InvitationsApi

## Load the API package
```dart
import 'package:api_client/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**acceptInvitation**](InvitationsApi.md#acceptinvitation) | **POST** /api/v1/invitations/{token}/accept | 
[**createInvitation**](InvitationsApi.md#createinvitation) | **POST** /api/v1/institutions/{iid}/invitations | 
[**listInvitations**](InvitationsApi.md#listinvitations) | **GET** /api/v1/institutions/{iid}/invitations | 
[**previewInvitation**](InvitationsApi.md#previewinvitation) | **GET** /api/v1/invitations/{token} | 
[**revokeInvitation**](InvitationsApi.md#revokeinvitation) | **DELETE** /api/v1/institutions/{iid}/invitations/{id} | 


# **acceptInvitation**
> AcceptResponse acceptInvitation(token)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getInvitationsApi();
final String token = token_example; // String | 

try {
    final response = api.acceptInvitation(token);
    print(response);
} catch on DioException (e) {
    print('Exception when calling InvitationsApi->acceptInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **token** | **String**|  | 

### Return type

[**AcceptResponse**](AcceptResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createInvitation**
> InvitationResponse createInvitation(iid, inviteRequest)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getInvitationsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final InviteRequest inviteRequest = ; // InviteRequest | 

try {
    final response = api.createInvitation(iid, inviteRequest);
    print(response);
} catch on DioException (e) {
    print('Exception when calling InvitationsApi->createInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 
 **inviteRequest** | [**InviteRequest**](InviteRequest.md)|  | 

### Return type

[**InvitationResponse**](InvitationResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listInvitations**
> BuiltList<InvitationResponse> listInvitations(iid)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getInvitationsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.listInvitations(iid);
    print(response);
} catch on DioException (e) {
    print('Exception when calling InvitationsApi->listInvitations: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **iid** | **String**|  | 

### Return type

[**BuiltList&lt;InvitationResponse&gt;**](InvitationResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **previewInvitation**
> InvitationPreview previewInvitation(token)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getInvitationsApi();
final String token = token_example; // String | 

try {
    final response = api.previewInvitation(token);
    print(response);
} catch on DioException (e) {
    print('Exception when calling InvitationsApi->previewInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **token** | **String**|  | 

### Return type

[**InvitationPreview**](InvitationPreview.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **revokeInvitation**
> revokeInvitation(iid, id)



### Example
```dart
import 'package:api_client/api.dart';

final api = ApiClient().getInvitationsApi();
final String iid = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.revokeInvitation(iid, id);
} catch on DioException (e) {
    print('Exception when calling InvitationsApi->revokeInvitation: $e\n');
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

