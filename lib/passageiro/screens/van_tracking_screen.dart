import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../app/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/passenger_controller.dart';
import '../models/live_van.dart';
import '../services/maps_config.dart';
import '../services/passageiro_services.dart';
import '../widgets/passenger_banners.dart';
import '../widgets/passenger_map.dart';
import '../widgets/passenger_state_view.dart';
import '../widgets/van_info_card.dart';

class VanTrackingScreen extends StatefulWidget {
  const VanTrackingScreen(
      {super.key, required this.services, required this.vanId});

  final PassageiroServices services;
  final String vanId;

  @override
  State<VanTrackingScreen> createState() => _VanTrackingScreenState();
}

class _VanTrackingScreenState extends State<VanTrackingScreen> {
  late final PassengerController _c =
      PassengerController(services: widget.services);
  final GlobalKey<PassengerMapState> _mapKey = GlobalKey<PassengerMapState>();

  bool _follow = true;
  List<LatLng> _trail = [];

  @override
  void initState() {
    super.initState();
    _c.init(askLocation: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) {
        final van = _c.vanById(widget.vanId);
        if (van != null && van.posicao != null) {
          _trail = [..._trail, van.posicao!];
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(van?.titulo ?? 'Rastreamento'),
            actions: [
              if (van != null && van.temPosicao)
                IconButton(
                  tooltip: _follow ? 'Seguindo a van' : 'Centralizar',
                  icon: Icon(
                    _follow
                        ? Icons.gps_fixed_rounded
                        : Icons.gps_not_fixed_rounded,
                    color: _follow ? AppColors.primary : AppColors.textMuted,
                  ),
                  onPressed: () {
                    setState(() => _follow = !_follow);
                    if (_follow && van.posicao != null) {
                      _mapKey.currentState?.centerOn(van.posicao!);
                    }
                  },
                ),
            ],
          ),
          body: _body(context, van),
        );
      },
    );
  }

  Widget _body(BuildContext context, LiveVan? van) {
    if (_c.loading && van == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (van == null) {
      return PassengerStateView(
        icon: Icons.directions_bus_filled_rounded,
        title: 'Van não encontrada',
        message: 'Esta van pode ter encerrado a viagem.',
        actionLabel: 'Voltar',
        onAction: () => Navigator.pop(context),
      );
    }
    if (!van.temPosicao) {
      return const PassengerStateView(
        icon: Icons.location_searching_rounded,
        title: 'Aguardando localização',
        message: 'A van aparece no mapa assim que o motorista iniciar a rota.',
      );
    }
    final mapa = MapsConfig.isAvailable
        ? PassengerMap(
            key: _mapKey,
            vans: [van],
            selectedVanId: van.id,
            route: van.rota,
            trail: _trail,
            followVanId: _follow ? van.id : null,
            showUserLocation: _c.locationAccess?.isGranted ?? false,
            userPosition: _c.userPosition,
            padding: const EdgeInsets.only(bottom: 170),
          )
        : const MapUnavailableView();
    return Stack(
      children: [
        Positioned.fill(child: mapa),
        Positioned(
          top: 12,
          left: 16,
          right: 16,
          child: PassengerBanners(controller: _c),
        ),
        Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: VanInfoCard(
            van: van,
            distanceMeters: _c.distanceTo(van),
            onDetails: () => Navigator.of(context).pushNamed(
              AppRoutes.passengerVan,
              arguments: van.id,
            ),
            onTrack: () {
              if (van.posicao != null) {
                setState(() => _follow = true);
                _mapKey.currentState?.centerOn(van.posicao!);
              }
            },
          ),
        ),
      ],
    );
  }
}
