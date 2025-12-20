import 'dart:math';

class MotivationalService {
  static final List<Map<String, String>> _characterMessages = [
    {
      'image': 'assets/kirby-feliz.png',
      'message': 'Kirby está feliz por ti, flaca',
      'character': 'Kirby'
    },
    {
      'image': 'assets/snoopy-hug.png',
      'message': 'Te mando un abrazo como Snoopy',
      'character': 'Snoopy'
    },
    {
      'image': 'assets/snoopy-inlove.png',
      'message': 'Estoy muy orgulloso de ti :)',
      'character': 'Snoopy'
    },
    {
      'image': 'assets/sapins-feliz.png',
      'message': 'VAMOS ALISS!',
      'character': 'Sapito'
    },
    {
      'image': 'assets/sapins-inlove.png',
      'message': 'Sos la cibersegura emprendedora más hermosa! <3',
      'character': 'Sapito'
    },
    {
      'image': 'assets/sapins-sacalengua.png',
      'message': 'SOS LA MEJOR!!',
      'character': 'Sapito'
    },
    {
      'image': 'assets/snoopy-us.png',
      'message': 'us :)',
      'character': 'Snoopy'
    },
  ];

  static final List<Map<String, String>> _successMessages = [
    {
      'image': 'assets/sapins-feliz.png',
      'message': 'FELICIDADES!!! SOS LA MEJOR',
      'character': 'Sapito'
    },
  ];

  static final Random _random = Random();

  static Map<String, String> getRandomMessage() {
    return _characterMessages[_random.nextInt(_characterMessages.length)];
  }

  static Map<String, String> getSuccessMessage() {
    return _successMessages[_random.nextInt(_successMessages.length)];
  }

  static List<Map<String, String>> getMessagesForContext(String context) {
    switch (context.toLowerCase()) {
      case 'success':
        return _successMessages;
      default:
        return _characterMessages;
    }
  }
}