import '../models/live_van.dart';
import '../models/passenger_route.dart';
import 'formatters.dart';

/// Previsão do horário de saída da próxima van em uma rota.
class DepartureEstimate {
  const DepartureEstimate({
    required this.nextDeparture,
    required this.minutesRemaining,
    required this.statusMessage,
    required this.intervalMinutes,
    this.nextVan,
  });

  final DateTime? nextDeparture;
  final int? minutesRemaining;
  final String statusMessage;
  final int intervalMinutes;
  final LiveVan? nextVan;

  bool get hasEstimate => minutesRemaining != null;

  factory DepartureEstimate.calculate(
    PassengerRoute route,
    List<LiveVan> vansOnRoute, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final interval = route.intervaloMinutos ?? 30;

    // 1. Procura vans em operação que já iniciaram a viagem
    final activeVans = vansOnRoute
        .where((v) => v.emOperacao && v.viagem?.iniciadaEm != null)
        .toList()
      ..sort((a, b) => b.viagem!.iniciadaEm!.compareTo(a.viagem!.iniciadaEm!));

    if (activeVans.isNotEmpty) {
      final lastTrip = activeVans.first;
      final lastStart = lastTrip.viagem!.iniciadaEm!;
      var nextTime = lastStart.add(Duration(minutes: interval));

      // Avança os intervalos caso o horário calculado já tenha passado
      while (nextTime.isBefore(reference)) {
        nextTime = nextTime.add(Duration(minutes: interval));
      }

      final remaining = nextTime.difference(reference).inMinutes;
      final remainingText = remaining <= 0 ? 'saindo agora' : 'em ~$remaining min';

      return DepartureEstimate(
        nextDeparture: nextTime,
        minutesRemaining: remaining,
        statusMessage: 'Próxima saída $remainingText (${PassengerFormat.hour(nextTime)})',
        intervalMinutes: interval,
        nextVan: lastTrip,
      );
    }

    // 2. Se nenhuma van está em viagem no momento, verifica se há vans disponíveis
    final availableVans =
        vansOnRoute.where((v) => v.status == VanStatus.disponivel).toList();
    if (availableVans.isNotEmpty) {
      return DepartureEstimate(
        nextDeparture: null,
        minutesRemaining: null,
        statusMessage: 'Van disponível no terminal · Saídas a cada $interval min',
        intervalMinutes: interval,
        nextVan: availableVans.first,
      );
    }

    // 3. Sem vans vinculadas ou operando no momento
    return DepartureEstimate(
      nextDeparture: null,
      minutesRemaining: null,
      statusMessage: 'Sem vans operando nesta rota no momento',
      intervalMinutes: interval,
      nextVan: null,
    );
  }
}
