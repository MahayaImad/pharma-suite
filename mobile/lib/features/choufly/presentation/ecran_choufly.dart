import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/themes.dart';
import '../../../core/widgets/coquille.dart';
import '../../../data/api/choufly_api.dart';
import '../../../data/api/client_api.dart';
import '../../../domain/choufly.dart';
import '../../../domain/format.dart';
import '../../stock/presentation/elements_stock.dart';
import '../application/choufly_providers.dart';
import 'logo_choufly.dart';
import 'menu_choufly.dart';

/// Largeur à partir de laquelle « Mes questions » s'affiche à gauche.
const _largeurDeuxVolets = 1000.0;

/// Choufly (design « carnet de questions ») : une question, un grand résultat
/// (chiffres clés, tableau, graphique, requête SQL) ; « Mes questions » à
/// gauche sur PC, dans un volet sur portable. Titulaire seulement.
class EcranChoufly extends ConsumerWidget {
  const EcranChoufly({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final etat = ref.watch(etatChouflyProvider);
    return Scaffold(
      body: SafeArea(
        child: etat.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: MessageErreur(erreur: e, reessayer: () => ref.invalidate(etatChouflyProvider)),
          ),
          data: (e) => LayoutBuilder(
            builder: (context, c) {
              final large = c.maxWidth >= _largeurDeuxVolets;
              final principal = _Principal(etat: e, large: large);
              if (!large) return principal;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 300,
                    child: ColoredBox(color: context.schema.surface, child: const _Historique()),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: principal),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Principal extends ConsumerStatefulWidget {
  const _Principal({required this.etat, required this.large});
  final EtatChoufly etat;
  final bool large;

  @override
  ConsumerState<_Principal> createState() => _PrincipalState();
}

class _PrincipalState extends ConsumerState<_Principal> {
  final _saisie = TextEditingController();

  @override
  void dispose() {
    _saisie.dispose();
    super.dispose();
  }

  void _poser([String? texte]) {
    if (texte != null) _saisie.text = texte;
    FocusScope.of(context).unfocus();
    ref.read(controleurChouflyProvider.notifier).demander(_saisie.text);
  }

  /// Page remise à zéro : question effacée, plus de résultat ni de question de suite.
  void _reinitialiser() {
    _saisie.clear();
    FocusScope.of(context).unfocus();
    ref.read(controleurChouflyProvider.notifier).reinitialiser();
  }

  @override
  Widget build(BuildContext context) {
    final resultat = ref.watch(controleurChouflyProvider);
    final marge = widget.large ? 28.0 : 16.0;
    return ListView(
      padding: EdgeInsets.fromLTRB(marge, widget.large ? 24 : 12, marge, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _EnTete(large: widget.large, surReinitialiser: resultat.enCours == null ? _reinitialiser : null),
                const SizedBox(height: 14),
                if (!widget.etat.actif) ...[
                  _Bandeau(
                    icone: Icons.power_off_outlined,
                    texte: widget.etat.raison ?? 'Choufly est désactivé.',
                    fond: context.etats.alerteDoux,
                    couleur: context.etats.alerte,
                  ),
                  const SizedBox(height: 12),
                ],
                _Saisie(
                  controleur: _saisie,
                  actif: widget.etat.actif && resultat.enCours == null,
                  large: widget.large,
                  surEnvoi: _poser,
                ),
                const SizedBox(height: 10),
                _Suggestions(
                  suggestions: widget.etat.suggestions,
                  actives: widget.etat.actif && resultat.enCours == null,
                  large: widget.large,
                  surChoix: _poser,
                ),
                const SizedBox(height: 16),
                _ZoneResultat(resultat: resultat, large: widget.large),
                const SizedBox(height: 14),
                _Bandeau(
                  icone: Icons.shield_outlined,
                  texte: widget.large
                      ? "Seule votre question et la structure de la base partent vers l'IA, noms de malades "
                            "et numéros d'assurance masqués. Les résultats restent dans la pharmacie."
                      : "Noms de malades masqués avant l'envoi. Les résultats restent dans la pharmacie.",
                  fond: context.etats.alerteDoux,
                  couleur: context.etats.alerte,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EnTete extends ConsumerWidget {
  const _EnTete({required this.large, required this.surReinitialiser});
  final bool large;
  final VoidCallback? surReinitialiser;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portable = MediaQuery.sizeOf(context).width < largeurPc;
    final autonome = ref.watch(chouflyAutonomeProvider);
    return Row(
      children: [
        LogoChoufly(taille: portable ? 30 : 40),
        SizedBox(width: portable ? 6 : 10),
        const Text(
          'Choufly',
          style: TextStyle(fontFamily: 'Sora', fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Align(alignment: AlignmentDirectional.centerStart, child: _LectureSeule()),
        ),
        IconButton(
          key: const ValueKey('reinitialiser'),
          tooltip: 'Nouvelle question (effacer la page)',
          iconSize: 20,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.restart_alt),
          onPressed: surReinitialiser,
        ),
        if (!large)
          IconButton(
            key: const ValueKey('ouvrir-historique'),
            tooltip: 'Mes questions',
            icon: const Icon(Icons.history),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => FractionallySizedBox(heightFactor: 0.8, child: _Historique(dansVolet: true)),
            ),
          ),
        if (autonome)
          const MenuChouflyAutonome()
        else if (portable)
          IconButton(
            tooltip: 'Retour',
            icon: const Icon(Icons.close),
            onPressed: () => context.canPop() ? context.pop() : context.go('/preferences'),
          ),
      ],
    );
  }
}

class _LectureSeule extends StatelessWidget {
  const _LectureSeule();

  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Choufly lit les données, il ne peut rien modifier.',
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: context.etats.bonDoux, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline, size: 14, color: context.etats.bon),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              'Lecture seule',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.etats.bon),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Bandeau extends StatelessWidget {
  const _Bandeau({required this.icone, required this.texte, required this.fond, required this.couleur});
  final IconData icone;
  final String texte;
  final Color fond, couleur;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(10)),
    child: Row(
      children: [
        Icon(icone, size: 17, color: couleur),
        const SizedBox(width: 8),
        Expanded(
          child: Text(texte, style: TextStyle(fontSize: 12.5, color: couleur)),
        ),
      ],
    ),
  );
}

class _Saisie extends StatelessWidget {
  const _Saisie({required this.controleur, required this.actif, required this.large, required this.surEnvoi});
  final TextEditingController controleur;
  final bool actif, large;
  final void Function([String?]) surEnvoi;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
    decoration: BoxDecoration(
      color: context.schema.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: actif ? context.schema.primary : context.couleurs.bord, width: 1.5),
    ),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            key: const ValueKey('saisie-question'),
            controller: controleur,
            enabled: actif,
            maxLength: 500,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => surEnvoi(),
            decoration: InputDecoration(
              border: InputBorder.none,
              counterText: '',
              hintText: large
                  ? 'Écrivez votre question… (ex. « combien de boîtes de Doliprane vendues en octobre ? »)'
                  : 'Votre question…',
            ),
          ),
        ),
        const SizedBox(width: 8),
        large
            ? FilledButton(
                key: const ValueKey('demander'),
                onPressed: actif ? () => surEnvoi() : null,
                child: const Text('Demander'),
              )
            : IconButton.filled(
                key: const ValueKey('demander'),
                tooltip: 'Demander',
                onPressed: actif ? () => surEnvoi() : null,
                icon: const Icon(Icons.send),
              ),
      ],
    ),
  );
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.suggestions, required this.actives, required this.large, required this.surChoix});
  final List<String> suggestions;
  final bool actives, large;
  final void Function([String?]) surChoix;

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();
    final puces = [
      for (final s in suggestions)
        ActionChip(
          label: Text(s),
          onPressed: actives ? () => surChoix(s) : null,
          shape: const StadiumBorder(),
          side: BorderSide(color: context.couleurs.bord),
          labelStyle: TextStyle(color: context.schema.primary, fontSize: 13),
        ),
    ];
    if (large) return Wrap(spacing: 8, runSpacing: 8, children: puces);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [for (final p in puces) Padding(padding: const EdgeInsets.only(right: 8), child: p)],
      ),
    );
  }
}

// ── Résultat ────────────────────────────────────────────────────────────────

class _Carte extends StatelessWidget {
  const _Carte({super.key, required this.child, this.padding = const EdgeInsets.all(18)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: context.schema.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: context.couleurs.bord),
    ),
    child: child,
  );
}

class _ZoneResultat extends ConsumerWidget {
  const _ZoneResultat({required this.resultat, required this.large});
  final ResultatChoufly resultat;
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enCours = resultat.enCours;
    final erreur = resultat.erreur;
    final reponse = resultat.reponse;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (enCours != null) ...[
          _Carte(
            key: const ValueKey('choufly-en-cours'),
            child: Row(
              children: [
                const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Choufly cherche…', style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                        '« $enCours »',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.couleurs.encre2, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (erreur != null) ...[_CarteErreur(erreur: erreur), const SizedBox(height: 12)],
        if (reponse != null)
          _CarteResultat(key: ValueKey('reponse-${reponse.id}'), reponse: reponse, large: large)
        else if (enCours == null && erreur == null)
          const _Accueil(),
      ],
    );
  }
}

class _Accueil extends StatelessWidget {
  const _Accueil();

  @override
  Widget build(BuildContext context) => _Carte(
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
    child: Column(
      children: [
        const LogoChoufly(taille: 96),
        const SizedBox(height: 12),
        const Text('Posez une question sur vos données', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: 6),
        Text(
          'Ventes, stock, achats, Chifa, caisse, équipe… Choufly écrit la requête, '
          "l'exécute en lecture seule et montre le résultat. Vous pouvez enchaîner : "
          '« et le mois d\'avant ? ».',
          textAlign: TextAlign.center,
          style: TextStyle(color: context.couleurs.encre2, fontSize: 13),
        ),
      ],
    ),
  );
}

class _CarteErreur extends ConsumerWidget {
  const _CarteErreur({required this.erreur});
  final ErreurChoufly erreur;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sql = erreur.sql;
    return Container(
      key: const ValueKey('choufly-erreur'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: context.etats.critiqueDoux, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(erreur.reseau ? Icons.wifi_off_rounded : Icons.error_outline, color: context.etats.critique),
              const SizedBox(width: 10),
              Expanded(
                child: Text(erreur.message, style: TextStyle(color: context.etats.critique)),
              ),
              IconButton(
                tooltip: 'Fermer',
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close, size: 18, color: context.etats.critique),
                onPressed: () => ref.read(controleurChouflyProvider.notifier).effacerErreur(),
              ),
            ],
          ),
          if (sql != null && sql.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Requête essayée :', style: TextStyle(fontSize: 12, color: context.etats.critique)),
            const SizedBox(height: 4),
            _BlocSql(sql: sql),
          ],
        ],
      ),
    );
  }
}

class _CarteResultat extends ConsumerStatefulWidget {
  const _CarteResultat({super.key, required this.reponse, required this.large});
  final ReponseChoufly reponse;
  final bool large;

  @override
  ConsumerState<_CarteResultat> createState() => _CarteResultatState();
}

class _CarteResultatState extends ConsumerState<_CarteResultat> {
  var _onglet = 0;

  List<(String, Widget Function())> _onglets(ReponseChoufly r) {
    final tableau = r.valeurUnique ? _ValeurUnique(reponse: r) : _Tableau(reponse: r);
    final sql = _BlocSql(sql: r.sql, copiable: true);
    final compris = Text(
      r.comprehension.isEmpty ? '—' : r.comprehension,
      style: TextStyle(color: context.couleurs.encre2, height: 1.4),
    );
    if (widget.large) {
      return [
        (
          r.aGraphique ? 'Tableau et graphique' : 'Résultat',
          () => r.aGraphique
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: tableau),
                    const SizedBox(width: 24),
                    SizedBox(width: 340, child: _Graphique(reponse: r)),
                  ],
                )
              : tableau,
        ),
        ('Requête SQL', () => sql),
        ('Ce que Choufly a compris', () => compris),
      ];
    }
    return [
      (r.valeurUnique ? 'Résultat' : 'Tableau', () => tableau),
      if (r.aGraphique) ('Graphique', () => _Graphique(reponse: r)),
      ('SQL', () => sql),
      ('Compris', () => compris),
    ];
  }

  void _copier() {
    Clipboard.setData(ClipboardData(text: widget.reponse.csv));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Résultat copié : collez-le dans Excel.')));
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.reponse;
    final onglets = _onglets(r);
    final onglet = _onglet.clamp(0, onglets.length - 1);
    final actions = [
      _BoutonAction(
        cle: 'garder',
        icone: r.garde ? Icons.star : Icons.star_border,
        libelle: r.garde ? 'Gardée' : 'Garder',
        compact: !widget.large,
        surAppui: () => ref.read(controleurChouflyProvider.notifier).garder(!r.garde),
      ),
      if (r.lignes.isNotEmpty)
        _BoutonAction(
          cle: 'copier-csv',
          icone: Icons.content_copy,
          libelle: 'CSV',
          compact: !widget.large,
          surAppui: _copier,
        ),
    ];
    return _Carte(
      padding: EdgeInsets.all(widget.large ? 22 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.titre.isEmpty ? r.question : r.titre,
                      style: TextStyle(fontSize: widget.large ? 19 : 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(r.resume, style: TextStyle(fontSize: 12.5, color: context.couleurs.encre3)),
                  ],
                ),
              ),
              ...actions,
            ],
          ),
          if (r.chiffres.isNotEmpty) ...[
            const SizedBox(height: 14),
            _Chiffres(chiffres: r.chiffres, colonnes: widget.large ? 3 : 2),
          ],
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (i, (libelle, _)) in onglets.indexed)
                  _Onglet(
                    key: ValueKey('onglet-$libelle'),
                    libelle: libelle,
                    actif: i == onglet,
                    surAppui: () => setState(() => _onglet = i),
                  ),
              ],
            ),
          ),
          Divider(height: 1, color: context.couleurs.bord),
          const SizedBox(height: 14),
          onglets[onglet].$2(),
        ],
      ),
    );
  }
}

class _BoutonAction extends StatelessWidget {
  const _BoutonAction({
    required this.cle,
    required this.icone,
    required this.libelle,
    required this.compact,
    required this.surAppui,
  });
  final String cle, libelle;
  final IconData icone;
  final bool compact;
  final VoidCallback surAppui;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 6),
    child: compact
        ? IconButton(
            key: ValueKey(cle),
            tooltip: libelle,
            onPressed: surAppui,
            icon: Icon(icone, color: context.schema.primary),
          )
        : OutlinedButton.icon(
            key: ValueKey(cle),
            onPressed: surAppui,
            icon: Icon(icone, size: 17),
            label: Text(libelle),
          ),
  );
}

class _Onglet extends StatelessWidget {
  const _Onglet({super.key, required this.libelle, required this.actif, required this.surAppui});
  final String libelle;
  final bool actif;
  final VoidCallback surAppui;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: surAppui,
    child: Container(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      margin: const EdgeInsets.only(right: 18),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: actif ? context.schema.primary : Colors.transparent, width: 2)),
      ),
      child: Text(
        libelle,
        style: TextStyle(
          fontSize: 13.5,
          color: actif ? context.schema.primary : context.couleurs.encre2,
          fontWeight: actif ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    ),
  );
}

class _Chiffres extends StatelessWidget {
  const _Chiffres({required this.chiffres, required this.colonnes});
  final List<ChiffreCle> chiffres;
  final int colonnes;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const ecart = 10.0;
      final largeur = (c.maxWidth - ecart * (colonnes - 1)) / colonnes;
      return Wrap(
        spacing: ecart,
        runSpacing: ecart,
        children: [
          for (final ch in chiffres)
            Container(
              width: largeur,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(color: context.couleurs.neutreDoux, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ch.libelle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: context.couleurs.encre2),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    chiffre(ch),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: context.schema.primary),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class _ValeurUnique extends StatelessWidget {
  const _ValeurUnique({required this.reponse});
  final ReponseChoufly reponse;

  @override
  Widget build(BuildContext context) {
    final c = reponse.colonnes.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(c.libelle, style: TextStyle(color: context.couleurs.encre2)),
        const SizedBox(height: 4),
        SelectableText(
          key: const ValueKey('valeur-unique'),
          cellule(reponse.lignes.first.first, c.type),
          style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: context.schema.primary),
        ),
      ],
    );
  }
}

/// Nombre de lignes montrées à l'écran ; le CSV copié contient tout.
const _lignesAffichees = 200;

class _Tableau extends StatelessWidget {
  const _Tableau({required this.reponse});
  final ReponseChoufly reponse;

  bool _chiffree(ColonneChoufly c) => c.type == 'montant' || c.type == 'nombre' || c.type == 'pourcentage';

  @override
  Widget build(BuildContext context) {
    final r = reponse;
    if (r.lignes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text('Aucune ligne ne correspond.', style: TextStyle(color: context.couleurs.encre2)),
      );
    }
    final lignes = r.lignes.take(_lignesAffichees).toList();
    Widget cellule_(String texte, {bool entete = false, bool droite = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(
        texte,
        textAlign: droite ? TextAlign.right : TextAlign.left,
        style: TextStyle(
          fontSize: 13,
          color: entete ? context.couleurs.encre2 : null,
          fontWeight: entete ? FontWeight.w500 : FontWeight.w400,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
    final table = Table(
      key: const ValueKey('tableau-resultat'),
      defaultColumnWidth: const IntrinsicColumnWidth(),
      border: TableBorder(horizontalInside: BorderSide(color: context.couleurs.bord)),
      children: [
        TableRow(
          decoration: BoxDecoration(color: context.couleurs.neutreDoux),
          children: [for (final c in r.colonnes) cellule_(c.libelle, entete: true, droite: _chiffree(c))],
        ),
        for (final l in lignes)
          TableRow(
            children: [
              for (final (i, c) in r.colonnes.indexed)
                cellule_(cellule(i < l.length ? l[i] : null, c.type), droite: _chiffree(c)),
            ],
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: c.maxWidth),
              child: table,
            ),
          ),
        ),
        if (r.lignes.length > _lignesAffichees || r.tronque)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              r.tronque
                  ? 'Résultat limité à ${r.nbLignes} lignes : précisez la question pour tout voir.'
                  : '$_lignesAffichees premières lignes affichées ; le CSV copié contient les ${r.nbLignes}.',
              style: TextStyle(fontSize: 12, color: context.couleurs.encre3),
            ),
          ),
      ],
    );
  }
}

/// Barres (classement) ou courbe (évolution) : étiquette en 1ʳᵉ colonne,
/// valeur en 2ᵉ. Dessiné sans bibliothèque.
class _Graphique extends StatelessWidget {
  const _Graphique({required this.reponse});
  final ReponseChoufly reponse;

  @override
  Widget build(BuildContext context) {
    final r = reponse;
    final etiquette = r.colonnes[0], valeur = r.colonnes[1];
    final points = [
      for (final l in r.lignes)
        if (l.length > 1 && l[1] is num) (cellule(l[0], etiquette.type), (l[1] as num).toDouble()),
    ];
    if (points.isEmpty) return const SizedBox.shrink();
    final titre = Text(valeur.libelle, style: TextStyle(fontSize: 12, color: context.couleurs.encre3));
    if (r.graphique == 'courbe') {
      return Column(
        key: const ValueKey('graphique-courbe'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          titre,
          const SizedBox(height: 8),
          SizedBox(
            height: 180,
            child: CustomPaint(
              painter: _Courbe([for (final p in points) p.$2], context.schema.primary, context.couleurs.bord),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(points.first.$1, style: TextStyle(fontSize: 11, color: context.couleurs.encre3)),
              const Spacer(),
              Text(points.last.$1, style: TextStyle(fontSize: 11, color: context.couleurs.encre3)),
            ],
          ),
        ],
      );
    }
    final barres = points.take(15).toList();
    final max = barres.map((p) => p.$2).fold<double>(0, math.max);
    return Column(
      key: const ValueKey('graphique-barres'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        titre,
        const SizedBox(height: 8),
        for (final (nom, v) in barres)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        nom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    Text(cellule(v, valeur.type), style: TextStyle(fontSize: 12, color: context.couleurs.encre2)),
                  ],
                ),
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: max <= 0 ? 0 : (v / max).clamp(0, 1),
                    minHeight: 10,
                    backgroundColor: context.couleurs.neutreDoux,
                    color: context.schema.primary,
                  ),
                ),
              ],
            ),
          ),
        if (points.length > barres.length)
          Text(
            '${barres.length} premiers sur ${points.length}',
            style: TextStyle(fontSize: 11, color: context.couleurs.encre3),
          ),
      ],
    );
  }
}

class _Courbe extends CustomPainter {
  _Courbe(this.valeurs, this.couleur, this.grille);
  final List<double> valeurs;
  final Color couleur, grille;

  @override
  void paint(Canvas canvas, Size taille) {
    final bas = valeurs.reduce(math.min), haut = valeurs.reduce(math.max);
    final min = math.min(0.0, bas), etendue = (haut - min) == 0 ? 1.0 : haut - min;
    final ligneGrille = Paint()
      ..color = grille
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = taille.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(taille.width, y), ligneGrille);
    }
    Offset point(int i) => Offset(
      valeurs.length == 1 ? taille.width / 2 : taille.width * i / (valeurs.length - 1),
      taille.height - (valeurs[i] - min) / etendue * taille.height,
    );
    final chemin = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < valeurs.length; i++) {
      chemin.lineTo(point(i).dx, point(i).dy);
    }
    canvas.drawPath(
      chemin,
      Paint()
        ..color = couleur
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    if (valeurs.length <= 40) {
      final rond = Paint()..color = couleur;
      for (var i = 0; i < valeurs.length; i++) {
        canvas.drawCircle(point(i), 3, rond);
      }
    }
  }

  @override
  bool shouldRepaint(_Courbe ancien) => ancien.valeurs != valeurs || ancien.couleur != couleur;
}

class _BlocSql extends StatelessWidget {
  const _BlocSql({required this.sql, this.copiable = false});
  final String sql;
  final bool copiable;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Container(
        key: const ValueKey('bloc-sql'),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 12, 40, 12),
        decoration: BoxDecoration(color: const Color(0xFF0F1B2B), borderRadius: BorderRadius.circular(10)),
        child: SelectableText(
          sql,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, height: 1.5, color: Color(0xFFCFE3FF)),
        ),
      ),
      if (copiable)
        Positioned(
          right: 2,
          top: 2,
          child: IconButton(
            tooltip: 'Copier la requête',
            icon: const Icon(Icons.content_copy, size: 16, color: Color(0xFFCFE3FF)),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: sql));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Requête copiée.')));
            },
          ),
        ),
    ],
  );
}

// ── Mes questions ───────────────────────────────────────────────────────────

class _Historique extends ConsumerWidget {
  const _Historique({this.dansVolet = false});
  final bool dansVolet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historique = ref.watch(historiqueChouflyProvider);
    final actuelle = ref.watch(controleurChouflyProvider.select((r) => r.reponse?.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20, dansVolet ? 0 : 24, 20, 6),
          child: const Text('Mes questions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        ),
        Expanded(
          child: historique.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(20),
              child: Text(ErreurApi.depuis(e).message, style: TextStyle(color: context.etats.critique)),
            ),
            data: (questions) {
              if (questions.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Vos questions apparaîtront ici. Gardez celles que vous relancez souvent (☆).',
                    style: TextStyle(color: context.couleurs.encre3, fontSize: 13),
                  ),
                );
              }
              final maintenant = DateTime.now().toUtc();
              return ListView(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                children: [
                  for (final (titre, liste) in groupesHistorique(questions, maintenant)) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 14, 8, 6),
                      child: Text(
                        titre.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11.5,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w600,
                          color: context.couleurs.encre3,
                        ),
                      ),
                    ),
                    for (final q in liste)
                      _ElementHistorique(
                        question: q,
                        actif: q.id == actuelle,
                        maintenant: maintenant,
                        surAppui: () {
                          if (dansVolet) Navigator.of(context).pop();
                          ref.read(controleurChouflyProvider.notifier).ouvrir(q);
                        },
                      ),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ElementHistorique extends StatelessWidget {
  const _ElementHistorique({
    required this.question,
    required this.actif,
    required this.maintenant,
    required this.surAppui,
  });
  final QuestionPassee question;
  final bool actif;
  final DateTime maintenant;
  final VoidCallback surAppui;

  @override
  Widget build(BuildContext context) {
    final q = question;
    final detail = q.erreur != null
        ? 'échec'
        : q.nbLignes == null
        ? ''
        : (q.nbLignes! <= 1 ? '${q.nbLignes} ligne' : '${q.nbLignes} lignes');
    final quand = horodatage(q.le, maintenant);
    return Material(
      color: actif ? context.schema.primaryContainer : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        key: ValueKey('question-${q.id}'),
        borderRadius: BorderRadius.circular(10),
        onTap: q.erreur != null ? null : surAppui,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (q.titre?.isNotEmpty ?? false) ? q.titre! : q.question,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: actif ? FontWeight.w600 : FontWeight.w500,
                        color: actif ? context.schema.onPrimaryContainer : null,
                      ),
                    ),
                    Text(
                      [quand, if (detail.isNotEmpty) detail].join(' · '),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: q.erreur != null ? context.etats.critique : context.couleurs.encre3,
                      ),
                    ),
                  ],
                ),
              ),
              if (q.garde) Icon(Icons.star, size: 16, color: context.etats.alerteIcone),
            ],
          ),
        ),
      ),
    );
  }
}
