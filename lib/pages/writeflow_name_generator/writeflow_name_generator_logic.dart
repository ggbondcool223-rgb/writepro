import 'dart:math';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../utils/index.dart';

class WriteflowNameGeneratorLogic extends GetxController {
  final selectedGender = 'male'.obs;
  final selectedCulture = 'english'.obs;
  final generatedNames = <String>[].obs;

  final Map<String, Map<String, List<String>>> nameDatabase = {
    'chinese': {
      'surnames': [
        'Zhang',
        'Wang',
        'Li',
        'Liu',
        'Chen',
        'Yang',
        'Huang',
        'Zhao',
        'Wu',
        'Zhou',
        'Xu',
        'Sun',
      ],
      'male': [
        'Wei',
        'Hao',
        'Ming',
        'Feng',
        'Jun',
        'Tao',
        'Lei',
        'Qiang',
        'Jie',
        'Kai',
        'Long',
        'Xiang',
      ],
      'female': [
        'Mei',
        'Xiu',
        'Ying',
        'Li',
        'Jing',
        'Yan',
        'Hua',
        'Fang',
        'Lan',
        'Xin',
        'Yun',
        'Lin',
      ],
      'neutral': [
        'Yu',
        'Xiao',
        'An',
        'Rui',
        'Chen',
        'Shi',
        'Yi',
        'Zhen',
        'Wen',
        'Bo',
        'Han',
        'Qi',
      ],
    },
    'english': {
      'male': [
        'James',
        'John',
        'Robert',
        'Michael',
        'William',
        'David',
        'Richard',
        'Thomas',
        'Charles',
        'Daniel',
        'Matthew',
        'Christopher',
      ],
      'female': [
        'Mary',
        'Patricia',
        'Jennifer',
        'Elizabeth',
        'Sarah',
        'Emily',
        'Jessica',
        'Ashley',
        'Sophia',
        'Emma',
        'Olivia',
        'Ava',
      ],
      'neutral': [
        'Alex',
        'Jordan',
        'Taylor',
        'Morgan',
        'Casey',
        'Riley',
        'Avery',
        'Quinn',
        'Sage',
        'River',
        'Phoenix',
        'Charlie',
      ],
      'surnames': [
        'Smith',
        'Johnson',
        'Williams',
        'Brown',
        'Jones',
        'Garcia',
        'Miller',
        'Davis',
        'Rodriguez',
        'Martinez',
        'Wilson',
        'Anderson',
      ],
    },
    'japanese': {
      'surnames': [
        'Sato',
        'Suzuki',
        'Takahashi',
        'Tanaka',
        'Watanabe',
        'Ito',
        'Yamamoto',
        'Nakamura',
        'Kobayashi',
        'Kato',
        'Yoshida',
        'Yamada',
      ],
      'male': [
        'Hiroshi',
        'Takeshi',
        'Kenji',
        'Kazuo',
        'Yuki',
        'Ryo',
        'Haruto',
        'Sota',
        'Yuuto',
        'Kaito',
        'Ren',
        'Hayato',
      ],
      'female': [
        'Sakura',
        'Yuki',
        'Hana',
        'Aiko',
        'Yui',
        'Rin',
        'Hina',
        'Mio',
        'Mei',
        'Saki',
        'Nana',
        'Yuna',
      ],
      'neutral': [
        'Akira',
        'Hikari',
        'Sora',
        'Natsuki',
        'Izumi',
        'Minato',
        'Kaede',
        'Haruki',
        'Shion',
        'Tsubasa',
        'Yuuki',
        'Asahi',
      ],
    },
    'korean': {
      'surnames': [
        'Kim',
        'Lee',
        'Park',
        'Choi',
        'Jung',
        'Kang',
        'Cho',
        'Yoon',
        'Jang',
        'Lim',
        'Han',
        'Oh',
      ],
      'male': [
        'Min-ho',
        'Ji-hoon',
        'Jae-sung',
        'Dong-hyun',
        'Seung-woo',
        'Tae-yang',
        'Hyun-woo',
        'Jin-woo',
        'Sang-min',
        'Jun-seo',
        'Woo-jin',
        'Joon-ho',
      ],
      'female': [
        'Min-ji',
        'Ji-woo',
        'Seo-yeon',
        'Ji-eun',
        'Hye-jin',
        'Yu-na',
        'Soo-min',
        'Ji-hyun',
        'Eun-ji',
        'Da-eun',
        'Ye-jin',
        'Na-young',
      ],
      'neutral': [
        'Hyun',
        'Jin',
        'Sung',
        'Min',
        'Jae',
        'Young',
        'Hae',
        'Seo',
        'Rae',
        'Bin',
        'Won',
        'Sun',
      ],
    },
    'ancient': {
      'male': [
        'Aldric',
        'Cedric',
        'Dorian',
        'Edmund',
        'Gareth',
        'Hadrian',
        'Lysander',
        'Magnus',
        'Orion',
        'Theron',
        'Valerian',
        'Zephyr',
      ],
      'female': [
        'Ariadne',
        'Celeste',
        'Elara',
        'Isolde',
        'Lyanna',
        'Morgana',
        'Ophelia',
        'Rosalind',
        'Seraphina',
        'Thalia',
        'Vivienne',
        'Zelda',
      ],
      'neutral': [
        'Ash',
        'Azure',
        'Cypress',
        'Echo',
        'Frost',
        'Haven',
        'Onyx',
        'Raven',
        'Sage',
        'Storm',
        'Vale',
        'Winter',
      ],
    },
  };

  @override
  void onInit() {
    super.onInit();
    generateNames();
  }

  void onGenderChanged(String gender) {
    selectedGender.value = gender;
    generateNames();
  }

  void onCultureChanged(String culture) {
    selectedCulture.value = culture;
    generateNames();
  }

  void generateNames() {
    final random = Random();
    final culture = nameDatabase[selectedCulture.value]!;
    final List<String> names = [];

    if (selectedCulture.value == 'chinese') {
      final surnames = culture['surnames']!;
      final givenNames = culture[selectedGender.value]!;
      for (int i = 0; i < 12; i++) {
        final surname = surnames[random.nextInt(surnames.length)];
        final given = givenNames[random.nextInt(givenNames.length)];
        names.add('$surname $given');
      }
    } else if ([
      'english',
      'japanese',
      'korean',
    ].contains(selectedCulture.value)) {
      final firstNames = culture[selectedGender.value]!;
      final surnames = culture['surnames']!;
      for (int i = 0; i < 12; i++) {
        final first = firstNames[random.nextInt(firstNames.length)];
        final surname = surnames[random.nextInt(surnames.length)];
        names.add('$first $surname');
      }
    } else {
      final nameList = culture[selectedGender.value]!;
      names.addAll(nameList);
    }

    generatedNames.value = names;
  }

  void onNameTap(String name) {
    Clipboard.setData(ClipboardData(text: name));
    successToast('Name copied: $name');
    Get.back();
  }

  void onBackTap() {
    Get.back();
  }

  void onRefreshTap() {
    generateNames();
    successToast('Names refreshed');
  }
}
