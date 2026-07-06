import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:radio_app/providers/radio_stations_data.dart';
import '../providers/radio_player.dart';
import 'heart_widget.dart';
import 'package:radio_player/radio_player.dart';
import '../models/radio_station.dart';

class RadioStationBox extends StatelessWidget {
  final String title;
  final String url;
  final String imageUrl;
  final bool isFavorite;
  final bool isPlaying;
  final int id;
  final bool isSearchScreen;

  RadioStationBox({
    required this.title,
    required this.url,
    required this.isPlaying,
    required this.isFavorite,
    required this.imageUrl,
    required this.id,
    this.isSearchScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    RStations radioStationsDataList = Provider.of<RStations>(context);

    List<RadioStation> lista = radioStationsDataList.getList;
    RPlayer rplayer = Provider.of<RPlayer>(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: isPlaying
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        elevation: isPlaying ? 4 : 1,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.vibrate();
            rplayer.changeStation(
                title: title, url: url, imageUrl: imageUrl, stationId: id);
            if (isSearchScreen) {
              radioStationsDataList.setareValoareCautare('');
              Navigator.pop(context);
            }
          },
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: imageUrl.isEmpty
                ? Container(
                    width: 56,
                    height: 56,
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(Icons.radio, color: Theme.of(context).colorScheme.primary),
                  )
                : imageUrl.toLowerCase().endsWith('.svg')
                    ? SvgPicture.network(
                        imageUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.contain,
                        placeholderBuilder: (context) => Container(
                          width: 56,
                          height: 56,
                          color: Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(Icons.radio, color: Theme.of(context).colorScheme.primary),
                        ),
                      )
                    : Image.network(
                        imageUrl,
                        headers: const {'User-Agent': 'RadioApp/1.0'},
                        width: 56,
                        height: 56,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 56,
                          height: 56,
                          color: Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(Icons.radio, color: Theme.of(context).colorScheme.primary),
                        ),
                      ),
          ),
            title: Text(
              title,
              style: TextStyle(
                fontWeight: isPlaying ? FontWeight.bold : FontWeight.normal,
                color: isPlaying
                    ? Theme.of(context).colorScheme.onPrimaryContainer
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
            trailing: Heart(isFavorite, () {
              radioStationsDataList.changeFavoriteStatus(title);
              radioStationsDataList.savesDataLocally();
            }),
          ),
        ),
      ),
    );
  }
}
