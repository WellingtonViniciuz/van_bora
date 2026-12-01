import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../models/passenger_route.dart';
import '../utils/departure_estimate.dart';

/// Cartão de rota na lista "Rotas disponíveis".
class RouteTile extends StatelessWidget {
  const RouteTile({
    super.key,
    required this.route,
    required this.vansEmOperacao,
    this.estimate,
    required this.onTap,
  });

  final PassengerRoute route;
  final int vansEmOperacao;
  final DepartureEstimate? estimate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ativa = vansEmOperacao > 0;
    final est = estimate;
    final intMin = route.intervaloMinutos ?? 30;
    final previsao = est != null && est.hasEstimate
        ? est.minutesRemaining! <= 0
            ? 'Saindo agora'
            : 'Próxima saída em aproximadamente ${est.minutesRemaining} minutos'
        : '';
    final label = [
      route.titulo,
      route.percurso,
      'Saídas a cada $intMin minutos',
      ativa
          ? '$vansEmOperacao ${vansEmOperacao == 1 ? 'van em rota' : 'vans em rota'}'
          : 'Nenhuma van em rota',
      if (previsao.isNotEmpty) previsao,
    ].join('. ');

    return Semantics(
      button: true,
      label: label,
      hint: 'Abre os detalhes da rota.',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.directions_bus_rounded,
                          color: AppColors.primary, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            route.titulo,
                            style: textTheme.titleMedium
                                ?.copyWith(color: AppColors.primary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            route.percurso,
                            style: textTheme.bodyMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.schedule_rounded,
                                  size: 14, color: AppColors.textMuted),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Saídas a cada $intMin min',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                      fontWeight: FontWeight.w500),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          ativa ? '$vansEmOperacao em rota' : 'Sem vans',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color:
                                ativa ? AppColors.success : AppColors.textMuted,
                          ),
                        ),
                        if (est != null && est.hasEstimate)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              est.minutesRemaining! <= 0
                                  ? 'Saindo agora'
                                  : 'Próxima: ~${est.minutesRemaining} min',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
