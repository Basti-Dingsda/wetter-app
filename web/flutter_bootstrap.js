{{flutter_js}}
{{flutter_build_config}}

// Flutter in einen eigenen Container laden statt in die ganze Seite.
// So bestimmen wir die Größe selbst und umgehen den iPhone-Fehler,
// bei dem Web-Apps vom Home-Bildschirm unten einen weißen Balken haben.
_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine({
      hostElement: document.getElementById('flutter-host'),
    });
    await appRunner.runApp();
  },
});
