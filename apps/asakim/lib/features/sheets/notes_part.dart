import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/device.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// Notes and pictures, on anything.
class NotesPart extends StatelessWidget {
  const NotesPart({required this.on, super.key});

  final Rec on;

  Future<void> _write(BuildContext context) async {
    var text = '';
    await openPanel<void>(
      context,
      title: context.t.addNote,
      children: (context) => [
        AField(context.t.note, child: AInput(value: '', lines: 5, autofocus: true, onChanged: (v) => text = v)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.side),
          child: AButton(
            context.t.save,
            onTap: () async {
              if (text.trim().isNotEmpty) await ledgerNow.save([ledgerNow.clerk(on.business).note(on, text: text.trim())]);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ),
      ],
    );
  }

  Future<void> _photo(BuildContext context) async {
    final t = context.t;
    final camera = await openPanel<bool>(
      context,
      title: t.addPhoto,
      children: (context) => [
        ARow(title: t.takePhoto, leading: const Icon(Icons.photo_camera_outlined, color: Tone.brand), onTap: () => Navigator.pop(context, true)),
        ARow(title: t.pickPhoto, leading: const Icon(Icons.image_outlined, color: Tone.brand), onTap: () => Navigator.pop(context, false)),
      ],
    );
    if (camera == null) return;
    final p = await locator<Device>().picture(camera: camera);
    if (p != null) await ledgerNow.save([ledgerNow.clerk(on.business).note(on, photo: p)]);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final notes = ledgerNow.notesOn(on.id);
    return ASection(
      t.notesPhotos,
      children: [
        for (final n in notes)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 6, 8, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (pictureOf(n.data['photo']) case final ImageProvider p)
                        ClipRRect(borderRadius: BorderRadius.circular(8), child: Image(image: p, semanticLabel: t.photo)),
                      if ((n.data['text'] as String? ?? '').isNotEmpty) Text(n.data['text'] as String, style: Type.body),
                      Text([n.author, context.day(n.data['day'] as String? ?? ledgerNow.today)].whereType<String>().join(' · '), style: Type.small),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: t.delete,
                  icon: const Icon(Icons.close, size: 20, color: Tone.soft),
                  onPressed: () async {
                    final u = await ledgerNow.notebook.delete([n]);
                    if (context.mounted) told(context, t.deleted, u);
                  },
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.side),
          child: Wrap(
            spacing: 24,
            children: [
              ALink(t.addNote, icon: Icons.edit_note, onTap: () => unawaited(_write(context))),
              ALink(t.addPhoto, icon: Icons.photo_camera_outlined, onTap: () => unawaited(_photo(context))),
            ],
          ),
        ),
      ],
    );
  }
}
