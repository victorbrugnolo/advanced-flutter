import 'package:advanced_flutter/domain/entities/next_event_player.dart';

import 'package:flutter_test/flutter_test.dart';

void main() {
  String initials(String name) =>
      NextEventPlayer(id: '', name: name, isConfirmed: true).initials;

  test('should return the first letter of the first and last names', () {
    expect(initials('Victor Brugnolo'), 'VB');
    expect(initials('Cristiano Ronaldo'), 'CR');
    expect(initials('Lionel Andrés Messi'), 'LM');
  });

  test('should return the first and second letter of the first name', () {
    expect(initials('Pedro'), 'PE');
    expect(initials('P'), 'P');
  });

  test('should convert initials to uppercase', () {
    expect(initials('cristiano ronaldo'), 'CR');
    expect(initials('lionel andrés messi'), 'LM');
    expect(initials('pedro'), 'PE');
    expect(initials('p'), 'P');
  });

  test('should return "-" for empty names', () {
    expect(initials(''), '-');
  });

  test('should ignore extra whitespaces', () {
    expect(initials('Cristiano Ronaldo '), 'CR');
    expect(initials(' Cristiano Ronaldo'), 'CR');
    expect(initials('Cristiano  Ronaldo'), 'CR');
    expect(initials(' Cristiano  Ronaldo '), 'CR');
    expect(initials(' Pedro '), 'PE');
    expect(initials(' P '), 'P');
    expect(initials(' '), '-');
    expect(initials('  '), '-');
  });
}
