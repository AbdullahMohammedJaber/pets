import 'package:pets/core/data/repo/booking/booking_repo.dart';
import 'package:pets/core/data/repo/chat/chat_repo.dart';
import 'package:pets/core/data/repo/notification/notification_repo.dart';
import 'package:pets/core/data/repo/pets/pets_repo.dart';
import 'package:pets/core/data/repo/profile/profile_repo.dart';
import 'package:pets/core/data/repo/provider/provider_repo.dart';
import 'package:pets/core/data/request/booking/booking_request.dart';
import 'package:pets/core/data/request/provider/search_filters.dart';
import 'package:pets/core/data/response/booking/booking_model.dart';
import 'package:pets/core/data/response/chat/chat_model.dart';
import 'package:pets/core/data/response/common/paged_response.dart';
import 'package:pets/core/data/response/notification/notification_model.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/data/response/profile/profile_model.dart';
import 'package:pets/core/data/response/provider/city_model.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/core/server/result.dart';

class PetsUseCase {
  final PetsRepo _repo;

  PetsUseCase(this._repo);

  Future<ApiResult<List<PetModel>>> getPets() => _repo.getPets();

  Future<ApiResult<PetModel>> getPet(String id) => _repo.getPet(id);

  Future<ApiResult<dynamic>> addPet(PetModel pet) => _repo.addPet(pet);

  Future<ApiResult<dynamic>> updatePet(PetModel pet) => _repo.updatePet(pet);

  Future<ApiResult<dynamic>> deletePet(String id) => _repo.deletePet(id);

  Future<ApiResult<List<PetTypeModel>>> getPetTypes() => _repo.getPetTypes();

  Future<ApiResult<List<PetBreedModel>>> getBreeds(int petTypeId) =>
      _repo.getBreeds(petTypeId);
}

class ProviderUseCase {
  final ProviderRepo _repo;

  ProviderUseCase(this._repo);

  Future<ApiResult<List<ServiceCategory>>> getCategories() =>
      _repo.getCategories();

  Future<ApiResult<List<CityModel>>> getCities() => _repo.getCities();

  Future<ApiResult<PagedResponse<ProviderModel>>> search(
    SearchFilters filters, {
    int page = 1,
    int pageSize = 50,
  }) => _repo.search(filters, page: page, pageSize: pageSize);

  Future<ApiResult<ProviderModel>> getProvider(String id) =>
      _repo.getProvider(id);
}

class BookingUseCase {
  final BookingRepo _repo;

  BookingUseCase(this._repo);

  Future<ApiResult<List<BookingModel>>> getBookings() => _repo.getBookings();

  Future<ApiResult<BookingModel>> getBooking(String id) =>
      _repo.getBooking(id);

  Future<ApiResult<String?>> createBooking(BookingRequest request) =>
      _repo.createBooking(request);

  Future<ApiResult<String?>> initiatePayment(String bookingId) =>
      _repo.initiatePayment(bookingId);

  Future<ApiResult<dynamic>> cancelBooking(BookingModel booking) =>
      _repo.cancelBooking(booking);

  Future<ApiResult<dynamic>> rescheduleBooking(
    BookingModel booking,
    RescheduleRequest request,
  ) => _repo.rescheduleBooking(booking, request);

  Future<ApiResult<List<TimeSlot>>> getAvailableTimes(
    AvailableTimesQuery query,
  ) => _repo.getAvailableTimes(query);
}

class ChatUseCase {
  final ChatRepo _repo;

  ChatUseCase(this._repo);

  Future<ApiResult<List<ConversationModel>>> getConversations() =>
      _repo.getConversations();

  Future<ApiResult<PagedResponse<MessageModel>>> getMessages(
    String conversationId, {
    required int page,
    required int pageSize,
  }) => _repo.getMessages(conversationId, page: page, pageSize: pageSize);

  Future<ApiResult<StartedConversation>> startConversation(
    String providerProfileId,
    String text, {
    String? attachmentUrl,
  }) => _repo.startConversation(
    providerProfileId,
    text,
    attachmentUrl: attachmentUrl,
  );

  Future<ApiResult<MessageModel?>> sendMessage(
    String conversationId,
    String text, {
    String? attachmentUrl,
  }) =>
      _repo.sendMessage(conversationId, text, attachmentUrl: attachmentUrl);
}

class NotificationUseCase {
  final NotificationRepo _repo;

  NotificationUseCase(this._repo);

  Future<ApiResult<PagedResponse<NotificationModel>>> getNotifications({
    required int page,
    required int pageSize,
  }) => _repo.getNotifications(page: page, pageSize: pageSize);

  Future<ApiResult<dynamic>> markAsRead(String id) => _repo.markAsRead(id);

  Future<ApiResult<int>> getUnreadCount() => _repo.getUnreadCount();
}

class ProfileUseCase {
  final ProfileRepo _repo;

  ProfileUseCase(this._repo);

  Future<ApiResult<UserProfile>> getProfile() => _repo.getProfile();

  Future<ApiResult<dynamic>> updateProfile(UserProfile profile) =>
      _repo.updateProfile(profile);

  Future<ApiResult<List<AddressModel>>> getAddresses() => _repo.getAddresses();

  Future<ApiResult<dynamic>> addAddress(AddressModel address) =>
      _repo.addAddress(address);

  Future<ApiResult<dynamic>> deleteAddress(String id) =>
      _repo.deleteAddress(id);

  Future<ApiResult<dynamic>> setDefaultAddress(String id) =>
      _repo.setDefaultAddress(id);

  Future<ApiResult<dynamic>> sendComplaint(String text, {String? imagePath}) =>
      _repo.sendComplaint(text, imagePath: imagePath);

  Future<ApiResult<String>> getTerms() => _repo.getTerms();
}
