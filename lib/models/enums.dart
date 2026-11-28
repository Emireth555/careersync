enum ApplicationStage {
  applied('Aplicado'),
  hrInterview('Entrevista RH'),
  technicalTest('Prueba técnica'),
  offer('Oferta'),
  rejected('Rechazado');

  const ApplicationStage(this.label);
  final String label;

  static ApplicationStage fromName(String? name) =>
      values.firstWhere((e) => e.name == name, orElse: () => applied);
}

enum WorkMode {
  remote('Remoto'),
  hybrid('Híbrido'),
  onsite('Presencial');

  const WorkMode(this.label);
  final String label;

  static WorkMode fromName(String? name) =>
      values.firstWhere((e) => e.name == name, orElse: () => remote);
}