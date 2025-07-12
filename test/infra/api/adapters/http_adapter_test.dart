import 'package:advanced_flutter/domain/entities/domain_error.dart';
import 'package:advanced_flutter/infra/api/adapters/http_adapter.dart';
import 'package:advanced_flutter/infra/types/json.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fakes.dart';
import '../clients/client_spy.dart';

void main() {
  late ClientSpy client;
  late HttpAdapter sut;
  late String url;

  setUp(() {
    client = ClientSpy();
    client.responseJson = '''
        {
            "groupName": "Flamengo",
            "country": "Brazil"
        }
    ''';
    sut = HttpAdapter(client: client);
    url = anyString();
  });

  group('get', () {
    test('should request with correct method', () async {
      await sut.get(url: url);
      expect(client.method, 'GET');
      expect(client.callsCount, 1);
    });

    test('should request with correct url', () async {
      await sut.get(url: url);
      expect(client.url, url);
    });

    test('should request with correct headers', () async {
      await sut.get(url: url);
      expect(client.headers?['content-type'], 'application/json');
      expect(client.headers?['accept'], 'application/json');
    });

    test('should append headers', () async {
      await sut.get(
        url: url,
        headers: {
          'custom-header': 'value',
          'custom-header-2': 'value-2',
          'custom-header-3': 123,
        },
      );
      expect(client.headers?['content-type'], 'application/json');
      expect(client.headers?['accept'], 'application/json');
      expect(client.headers?['custom-header'], 'value');
      expect(client.headers?['custom-header-2'], 'value-2');
      expect(client.headers?['custom-header-3'], '123');
    });

    test('should request with correct path params', () async {
      url = 'https://example.com/events/:id/:type/:number_of_people';
      await sut.get(
        url: url,
        params: {'id': '123', 'type': 'event', 'number_of_people': 10},
      );
      expect(client.url, 'https://example.com/events/123/event/10');
    });

    test('should request with optional path params', () async {
      url = 'https://example.com/events/:id/:type';
      await sut.get(url: url, params: {'id': '123', 'type': null});
      expect(client.url, 'https://example.com/events/123');
    });

    test('should request with invalid path params', () async {
      url = 'https://example.com/events/:id/:type';
      await sut.get(url: url, params: {'identifier': '123'});
      expect(client.url, url);
    });

    test('should request with correct query strings', () async {
      await sut.get(
        url: url,
        qs: {"name": "value", "city": "value2", "age": 30},
      );
      expect(client.url, '$url?name=value&city=value2&age=30');
    });

    test('should request with correct query strings and path params', () async {
      url = 'https://example.com/events/:id/:type/next_event';
      await sut.get(
        url: url,
        params: {'id': '123', 'type': 'concert'},
        qs: {"name": "value", "city": "value2"},
      );
      expect(
        client.url,
        'https://example.com/events/123/concert/next_event?name=value&city=value2',
      );
    });

    test('should throw UnexpectedError on 400', () async {
      client.simulateBadRequestError();
      final future = sut.get(url: url);
      expect(future, throwsA(DomainError.unexpected));
    });

    test('should throw UnexpectedError on 401', () async {
      client.simulateUnauthorizedError();
      final future = sut.get(url: url);
      expect(future, throwsA(DomainError.sessionExpired));
    });

    test('should throw UnexpectedError on 403', () async {
      client.simulateForbiddenError();
      final future = sut.get(url: url);
      expect(future, throwsA(DomainError.unexpected));
    });

    test('should throw UnexpectedError on 404', () async {
      client.simulateNotFoundError();
      final future = sut.get(url: url);
      expect(future, throwsA(DomainError.unexpected));
    });

    test('should throw UnexpectedError on 500', () async {
      client.simulateServerError();
      final future = sut.get(url: url);
      expect(future, throwsA(DomainError.unexpected));
    });

    test('should return a Map', () async {
      final data = await sut.get<Json>(url: url);
      expect(data['groupName'], 'Flamengo');
      expect(data['country'], 'Brazil');
    });

    test('should return a List', () async {
      client.responseJson = '''
        [
            {
                "groupName": "Flamengo",
                "country": "Brazil"
            },
            {
                "groupName": "Real Madrid",
                "country": "Spain"
            }
        ]
        ''';
      final data = await sut.get<JsonArray>(url: url);
      expect(data[0]['groupName'], 'Flamengo');
      expect(data[0]['country'], 'Brazil');
      expect(data[1]['groupName'], 'Real Madrid');
      expect(data[1]['country'], 'Spain');
    });

    test('should return a map with list', () async {
      client.responseJson = '''
        {
            "league": "Club World Cup",
            "teams":  [
                    {
                        "groupName": "Flamengo",
                        "country": "Brazil"
                    },
                    {
                        "groupName": "Real Madrid",
                        "country": "Spain"
                    }
                ]

        }
        ''';
      final data = await sut.get<Json>(url: url);
      expect(data['league'], 'Club World Cup');
      expect(data['teams'][0]['groupName'], 'Flamengo');
      expect(data['teams'][0]['country'], 'Brazil');
      expect(data['teams'][1]['groupName'], 'Real Madrid');
      expect(data['teams'][1]['country'], 'Spain');
    });

    test('should return null on 204', () async {
      client.simulateNoContent();
      final data = await sut.get(url: url);
      expect(data, isNull);
    });
  });
}
