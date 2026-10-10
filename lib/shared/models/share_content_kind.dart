enum ShareContentKind { file, text, link }

ShareContentKind parseShareContentKind(Object? value) => switch (value) {
      'text' => ShareContentKind.text,
      'link' => ShareContentKind.link,
      _ => ShareContentKind.file,
    };
