import 'package:material_ui/material_ui.dart';

/// The photo of the club with the prototype's gradient, which ensures the text contrast.
class LoginBackground extends StatelessWidget {
  const LoginBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0, 0.42, 0.72, 1],
            colors: [
              Color(0x94000000),
              Color(0xB3000000),
              Color(0xCC000000),
              Color(0xF0000000),
            ],
          ),
        ),
        child: Image(
          image: AssetImage('assets/imagenes/login.png'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
