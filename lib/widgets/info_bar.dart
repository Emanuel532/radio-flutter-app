import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:radio_app/models/radio_station.dart';
import 'package:radio_app/providers/radio_player.dart';
import 'package:radio_app/providers/radio_stations_data.dart';
import 'package:radio_player/radio_player.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'dart:async';
import 'package:perfect_volume_control/perfect_volume_control.dart';

class NowPlayingSheetContent extends StatefulWidget {
  final RPlayer radioPlayer;

  const NowPlayingSheetContent({Key? key, required this.radioPlayer}) : super(key: key);

  @override
  _NowPlayingSheetContentState createState() => _NowPlayingSheetContentState();
}

class _NowPlayingSheetContentState extends State<NowPlayingSheetContent> {
  double currentVolume = 0.5;
  late StreamSubscription<double> _volumeSubscription;

  void _onRadioPlayerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.radioPlayer.addListener(_onRadioPlayerChanged);
    PerfectVolumeControl.hideUI = false; // Optional: hide system UI
    Future.delayed(Duration.zero, () async {
      currentVolume = await PerfectVolumeControl.getVolume();
      if (mounted) setState(() {});
    });
    _volumeSubscription = PerfectVolumeControl.stream.listen((volume) {
      if (mounted) setState(() => currentVolume = volume);
    });
  }

  @override
  void dispose() {
    widget.radioPlayer.removeListener(_onRadioPlayerChanged);
    _volumeSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            width: 50,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 50),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: widget.radioPlayer.nowPlayingRadioImage.isEmpty
                ? Container(
                    height: 280,
                    width: 280,
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(Icons.radio, size: 120, color: Theme.of(context).colorScheme.primary),
                  )
                : widget.radioPlayer.nowPlayingRadioImage.toLowerCase().endsWith('.svg')
                    ? SvgPicture.network(
                        widget.radioPlayer.nowPlayingRadioImage,
                        height: 280,
                        width: 280,
                        fit: BoxFit.contain,
                        placeholderBuilder: (context) => Container(
                          height: 280,
                          width: 280,
                          color: Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(Icons.radio, size: 120, color: Theme.of(context).colorScheme.primary),
                        ),
                      )
                    : Image.network(
                        widget.radioPlayer.nowPlayingRadioImage,
                        headers: const {'User-Agent': 'RadioApp/1.0'},
                        height: 280,
                        width: 280,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 280,
                          width: 280,
                          color: Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(Icons.radio, size: 120, color: Theme.of(context).colorScheme.primary),
                        ),
                      ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              widget.radioPlayer.nowPlayingRadioTitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Metadata section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              widget.radioPlayer.currentMetadata.isEmpty
                  ? 'Playing Broadcast...'
                  : widget.radioPlayer.currentMetadata,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ),
          const Spacer(),
          // Volume slider UI
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Row(
              children: [
                Icon(Icons.volume_down, color: Theme.of(context).colorScheme.primary),
                Expanded(
                  child: Slider(
                    value: currentVolume,
                    activeColor: Theme.of(context).colorScheme.primary,
                    onChanged: (val) {
                      setState(() => currentVolume = val);
                      PerfectVolumeControl.setVolume(val);
                    },
                  ),
                ),
                Icon(Icons.volume_up, color: Theme.of(context).colorScheme.primary),
              ],
            ),
          ),
          const SizedBox(height: 20),
          IconButton(
            iconSize: 96,
            color: Theme.of(context).colorScheme.primary,
            icon: Icon(widget.radioPlayer.isRadioPlaying
                ? Icons.pause_circle_filled
                : Icons.play_circle_fill),
            onPressed: () {
              if (widget.radioPlayer.isRadioPlaying) {
                widget.radioPlayer.stopRadio();
              } else {
                widget.radioPlayer.startRadio();
              }
            },
          ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }
}

class InfoBar extends StatelessWidget {
  final double calculatedHeight;

  InfoBar(this.calculatedHeight);

  void _showNowPlayingSheet(BuildContext context, RPlayer radioPlayer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => NowPlayingSheetContent(radioPlayer: radioPlayer),
    );
  }

  @override
  Widget build(BuildContext context) {
    RPlayer radioPlayer = Provider.of<RPlayer>(context);

    return GestureDetector(
      onTap: () {
        if (radioPlayer.nowPlayingRadioImage != '') {
          _showNowPlayingSheet(context, radioPlayer);
        }
      },
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity != null &&
            details.primaryVelocity! < 0 &&
            radioPlayer.nowPlayingRadioImage != '') {
          _showNowPlayingSheet(context, radioPlayer);
        }
      },
      child: Container(
        width: double.infinity,
        height: calculatedHeight,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: radioPlayer.nowPlayingRadioImage != ''
            ? radioPlayer.isNewStationLoading
                ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        strokeWidth: 4,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ])
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: radioPlayer.nowPlayingRadioImage.toLowerCase().endsWith('.svg')
                            ? SvgPicture.network(
                                radioPlayer.nowPlayingRadioImage,
                                height: 60,
                                width: 60,
                                fit: BoxFit.contain,
                                placeholderBuilder: (context) => Container(
                                  height: 60,
                                  width: 60,
                                  color: Theme.of(context).colorScheme.primaryContainer,
                                  child: Icon(Icons.radio, size: 30, color: Theme.of(context).colorScheme.onPrimaryContainer),
                                ),
                              )
                            : Image.network(
                                radioPlayer.nowPlayingRadioImage,
                                headers: const {'User-Agent': 'RadioApp/1.0'},
                                height: 60,
                                width: 60,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  height: 60,
                                  width: 60,
                                  color: Theme.of(context).colorScheme.primaryContainer,
                                  child: Icon(Icons.radio, size: 30, color: Theme.of(context).colorScheme.onPrimaryContainer),
                                ),
                              ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          radioPlayer.nowPlayingRadioTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          if (radioPlayer.isRadioPlaying) {
                            radioPlayer.stopRadio();
                          } else {
                            radioPlayer.startRadio();
                          }
                        },
                        icon: Icon(
                          radioPlayer.isRadioPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                        iconSize: 56,
                      )
                    ]),
                  )
            : Center(
                child: Text(
                  'Select a radio station!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
      ),
    );
  }
}
