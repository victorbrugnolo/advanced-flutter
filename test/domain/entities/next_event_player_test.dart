import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

class NextEventPlayer {
  final String id;
  final String name;
  final String? photo;
  final String? position;
  final bool isConfirmed;
  final DateTime? confirmationDate;

  NextEventPlayer({
    required this.id,
    required this.name,
    required this.isConfirmed,
    this.photo,
    this.position,
    this.confirmationDate,
  });

  String getInitials() {
    final names = name.split(' ');
    final firstChar = names.first[0];
    final lastChar = names.last[0];
    return '$firstChar$lastChar';
  }
}

void main() {
  test('should return the first letter of the first and last names', () {
    final player = NextEventPlayer(
      id: '',
      name: 'Victor Brugnolo',
      isConfirmed: true,
    );
    expect(player.getInitials(), 'VB');

    final playerTwo = NextEventPlayer(
      id: '',
      name: 'Cristiano Ronaldo',
      isConfirmed: true,
    );
    expect(playerTwo.getInitials(), 'CR');

    final playerThree = NextEventPlayer(
      id: '',
      name: 'Lionel Andrés Messi',
      isConfirmed: true,
    );
    expect(playerThree.getInitials(), 'LM');
  });
}
