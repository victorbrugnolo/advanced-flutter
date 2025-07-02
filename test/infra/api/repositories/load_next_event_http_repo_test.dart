import 'package:advanced_flutter/domain/entities/domain_error.dart';
import 'package:advanced_flutter/infra/api/repositories/load_next_event_http_repo.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../api/client/http_client_spy.dart';

void main() {
  late String groupId;
  late String url;
  late HttpClientSpy httpClient;
  late LoadNextEventHttpRepository sut;

  setUpAll(() {
    url = 'https://example.com/events/:groupId/next_event';
  });

  setUp(() {
    groupId = anyString();
    httpClient = HttpClientSpy();
    httpClient.responseJson = '''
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
    sut = LoadNextEventHttpRepository(httpClient: httpClient, url: url);
  });

  test('should request with correct http method', () async {
    await sut.loadNextEvent(groupId: groupId);
    expect(httpClient.method, 'GET');
    expect(httpClient.callsCount, 1);
  });

  test('should request with correct url', () async {
    await sut.loadNextEvent(groupId: groupId);
    expect(httpClient.url, 'https://example.com/events/$groupId/next_event');
  });

  test('should request with correct headers', () async {
    await sut.loadNextEvent(groupId: groupId);
    expect(httpClient.headers?['content-type'], 'application/json');
    expect(httpClient.headers?['accept'], 'application/json');
  });

  test('should return NextEvent on 200', () async {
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

  test('should throw UnexpectedError on 400', () async {
    httpClient.simulateBadRequestError();
    final future = sut.loadNextEvent(groupId: groupId);
    expect(future, throwsA(DomainError.unexpected));
  });

  test('should throw SessionExpiredError on 401', () async {
    httpClient.simulateUnauthorizedError();
    final future = sut.loadNextEvent(groupId: groupId);
    expect(future, throwsA(DomainError.sessionExpired));
  });

  test('should throw UnexpectedError on 403', () async {
    httpClient.simulateForbiddenError();
    final future = sut.loadNextEvent(groupId: groupId);
    expect(future, throwsA(DomainError.unexpected));
  });

  test('should throw UnexpectedError on 404', () async {
    httpClient.simulateNotFoundError();
    final future = sut.loadNextEvent(groupId: groupId);
    expect(future, throwsA(DomainError.unexpected));
  });

  test('should throw UnexpectedError on 500', () async {
    httpClient.simulateServerError();
    final future = sut.loadNextEvent(groupId: groupId);
    expect(future, throwsA(DomainError.unexpected));
  });
}
