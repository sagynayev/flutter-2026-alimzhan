import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;
  int loadCalls = 0;

  static const _users = [
    User(
      id: 1,
      name: 'Alim Student',
      username: 'alim',
      email: 'alim@example.com',
      phone: '+7 700 111 22 33',
      website: 'kbtu.edu.kz',
      address: Address(
        street: 'Tole bi',
        suite: '59',
        city: 'Almaty',
        zipcode: '050000',
        geo: Geo(lat: 43.2389, lng: 76.8897),
      ),
      company: (name: 'KBTU', catchPhrase: 'Study and build'),
      companyBs: 'mobile development',
    ),
    User(
      id: 2,
      name: 'Dana Tester',
      username: 'dana',
      email: 'dana@example.com',
      phone: '+7 701 444 55 66',
      website: null,
      address: Address(
        street: 'Abay',
        suite: '10',
        city: 'Astana',
        zipcode: '010000',
        geo: Geo(lat: 51.1694, lng: 71.4491),
      ),
      company: (name: 'Demo', catchPhrase: 'Offline first'),
      companyBs: 'testing',
    ),
  ];

  @override
  Future<UsersResult> getAll() async {
    loadCalls++;
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
    return (items: _users, fromCache: false);
  }

  @override
  Future<User> getById(int id) async =>
      _users.firstWhere((user) => user.id == id);

  @override
  Future<User> create(User draft) async => User(
    id: 3,
    name: draft.name,
    username: draft.username,
    email: draft.email,
    phone: draft.phone,
    website: draft.website,
    address: draft.address,
    company: draft.company,
    companyBs: draft.companyBs,
  );

  @override
  void close() {}
}
