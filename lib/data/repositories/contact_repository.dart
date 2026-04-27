import '../services/api_service.dart';
import '../../core/config/api_config.dart';
import '../models/contact_model.dart';

class ContactRepository {
  final ApiService _api;

  ContactRepository(this._api);

  Future<List<ContactModel>> getContacts() async {
    final response = await _api.get(ApiConfig.contacts);
    final list = response.data as List;
    return list.map((e) => ContactModel.fromJson(e)).toList();
  }

  Future<ContactModel> createContact(ContactModel contact) async {
    final response = await _api.post(ApiConfig.contacts, data: contact.toJson());
    return ContactModel.fromJson(response.data);
  }

  Future<ContactModel> updateContact(String id, ContactModel contact) async {
    final response = await _api.put('${ApiConfig.contacts}/$id', data: contact.toJson());
    return ContactModel.fromJson(response.data);
  }

  Future<void> deleteContact(String id) async {
    await _api.delete('${ApiConfig.contacts}/$id');
  }
}
