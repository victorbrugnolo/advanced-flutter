import 'package:advanced_flutter/domain/entities/next_event.dart';
import 'package:advanced_flutter/domain/entities/next_event_player.dart';
import 'package:advanced_flutter/domain/repositories/load_next_event_repo.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fakes.dart';

class LoadNextEventApiRepository implements LoadNextEventRepository {
  final HttpGetClient httpClient;
  final String url;

  LoadNextEventApiRepository({required this.httpClient, required this.url});

  @override
  Future<NextEvent> loadNextEvent({required String groupId}) async {
    final event = await httpClient.get(url: url, params: {"groupId": groupId});

    return NextEvent(
      groupName: event['groupName'],
      date: DateTime.parse(event['date']),
      players:
          event['players']
              .map<NextEventPlayer>(
                (player) => NextEventPlayer(
                  id: player['id'],
                  name: player['name'],
                  isConfirmed: player['isConfirmed'],
                  position: player['position'],
                  photo: player['photo'],
                  confirmationDate: DateTime.tryParse(
                    player['confirmationDate'] ?? '',
                  ),
                ),
              )
              .toList(),
    );
  }
}

abstract class HttpGetClient {
  Future<dynamic> get({required String url, Map<String, String>? params});
}

class HttpGetClientSpy implements HttpGetClient {
  String? url;
  int callsCount = 0;
  Map<String, String>? params;
  dynamic response = '''
    {
        "groupName": "Flamengo",
        "date": "2025-06-30T10:30",
        "players": [
            {
            "id": "1",
            "name": "Bruno Henrique",
            "isConfirmed": true
            },
            {
            "id": "2",
            "name": "Leo Pereira",
            "isConfirmed": false,
            "position": "Defender",
            "photo": "https://example.com/photo.jpg",
            "confirmationDate": "2025-06-29T11:00"
            }
        ]
    }
  ''';

  @override
  Future<dynamic> get({
    required String url,
    Map<String, String>? params,
  }) async {
    this.url = url;
    this.params = params;
    callsCount++;
    return response;
  }
}

void main() {
  late String groupId;
  late String url;
  late HttpGetClientSpy httpClient;
  late LoadNextEventApiRepository sut;

  setUp(() {
    groupId = anyString();
    url = anyString();
    httpClient = HttpGetClientSpy();
    httpClient.response = {
      "groupName": "Flamengo",
      "date": "2025-06-30T10:30",
      "players": [
        {"id": "1", "name": "Bruno Henrique", "isConfirmed": true},
        {
          "id": "2",
          "name": "Leo Pereira",
          "isConfirmed": false,
          "position": "Defender",
          "photo": "https://example.com/photo.jpg",
          "confirmationDate": "2025-06-29T11:00",
        },
      ],
    };
    sut = LoadNextEventApiRepository(httpClient: httpClient, url: url);
  });

  test('should call HttpClient with correct input', () async {
    await sut.loadNextEvent(groupId: groupId);
    expect(httpClient.url, url);
    expect(httpClient.params, {"groupId": groupId});
    expect(httpClient.callsCount, 1);
  });

  test('should return NextEvent on success', () async {
    final event = await sut.loadNextEvent(groupId: groupId);
    expect(event.groupName, 'Flamengo');

    expect(event.date, DateTime(2025, 6, 30, 10, 30));
    expect(event.players[0].id, '1');
    expect(event.players[0].name, 'Bruno Henrique');
    expect(event.players[0].isConfirmed, true);

    expect(event.players[1].id, '2');
    expect(event.players[1].name, 'Leo Pereira');
    expect(event.players[1].isConfirmed, false);
    expect(event.players[1].position, 'Defender');
    expect(event.players[1].photo, 'https://example.com/photo.jpg');
    expect(event.players[1].confirmationDate, DateTime(2025, 6, 29, 11, 00));
  });
}
