import 'package:dio/dio.dart';
import 'package:durelle/data/models.dart';
import 'package:durelle/ui/errors.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Channel parses catalog item', () {
    final channel = Channel.fromJson({
      'id': 'tf1',
      'name': 'TF1',
      'images': {'logo': '/logos/tf1.png'},
      'ids': {'tvg': 'TF1.fr'},
      'tags': ['France', 'Généraliste'],
      'epg': [
        {
          'title': 'Journal',
          'start': DateTime.now()
              .subtract(const Duration(minutes: 5))
              .toIso8601String(),
          'end': DateTime.now()
              .add(const Duration(minutes: 30))
              .toIso8601String(),
        },
      ],
    });

    expect(channel.id, 'tf1');
    expect(channel.name, 'TF1');
    expect(channel.logo, 'https://huhu.bz/logos/tf1.png');
    expect(channel.tvgId, 'TF1.fr');
    expect(channel.tags, ['France', 'Généraliste']);
    expect(channel.now?.title, 'Journal');
  });

  test('CatalogPage reads cursor and countries', () {
    final page = CatalogPage.fromJson({
      'items': [
        {'id': 'a', 'name': 'A'},
      ],
      'nextCursor': 'abc',
      'features': {
        'filter': [
          {
            'id': 'group',
            'values': [
              {'id': 'France'},
              {'id': 'Belgique'},
            ],
          },
        ],
      },
    });

    expect(page.items.length, 1);
    expect(page.cursor, 'abc');
    expect(page.countries, ['France', 'Belgique']);
  });

  test('displayChannelName cleans catalog suffixes and casing', () {
    expect(displayChannelName('13 EME RUE HD (7)'), '13ème Rue');
    expect(displayChannelName('6TER (6)'), '6TER');
    expect(displayChannelName('[KSA] KSA SSC 1 (1)'), 'KSA SSC 1');
    expect(displayChannelName('(ALGERIA) EL BILAD TV (1)'), 'El Bilad TV');
    expect(displayChannelName('TF1 FHD (1)'), 'TF1');
    expect(displayChannelName("L'EQUIPE (6)"), "L'Équipe");
    expect(displayChannelName('FRANCE 2 (7)'), 'France 2');
    expect(displayChannelName('AB3 HD (7)'), 'AB3');
    expect(displayChannelName('Canal+ Cinéma'), 'Canal+ Cinéma');
  });

  test('friendlyError hides raw DioException text', () {
    final denied = DioException(
      requestOptions: RequestOptions(path: 'https://huhu.bz'),
      response: Response(
        requestOptions: RequestOptions(path: 'https://huhu.bz'),
        statusCode: 403,
      ),
      type: DioExceptionType.badResponse,
    );
    expect(friendlyError(denied), contains('refusé'));
    expect(friendlyError(denied), isNot(contains('DioException')));
  });
}
