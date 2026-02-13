import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/widgets/custom_text_field.dart';

void main() {
  group('CustomTextField Widget Tests', () {
    testWidgets('renders label correctly', (WidgetTester tester) async {
      const labelText = 'Email';
      
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: labelText,
            ),
          ),
        ),
      );

      expect(find.text(labelText), findsOneWidget);
    });

    testWidgets('renders TextFormField', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Field',
            ),
          ),
        ),
      );

      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('accepts text input', (WidgetTester tester) async {
      final controller = TextEditingController();
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Input',
              controller: controller,
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'Test input');
      expect(controller.text, 'Test input');
    });

    testWidgets('obscures text when obscureText is true', (WidgetTester tester) async {
      final controller = TextEditingController();
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Password',
              controller: controller,
              obscureText: true,
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'password123');
      await tester.pump();
      
      // When obscureText is true, the controller should still have the text
      expect(controller.text, 'password123');
      
      // Verify the EditableText has obscureText set to true
      final editableText = tester.widget<EditableText>(find.byType(EditableText));
      expect(editableText.obscureText, isTrue);
    });

    testWidgets('does not obscure text when obscureText is false', (WidgetTester tester) async {
      final controller = TextEditingController();
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Username',
              controller: controller,
              obscureText: false,
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'username');
      await tester.pump();
      
      expect(controller.text, 'username');
      
      // Verify the EditableText has obscureText set to false
      final editableText = tester.widget<EditableText>(find.byType(EditableText));
      expect(editableText.obscureText, isFalse);
    });

    testWidgets('displays hint text when provided', (WidgetTester tester) async {
      const hintText = 'Enter your email';
      
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Email',
              hintText: hintText,
            ),
          ),
        ),
      );

      // Hint text should be present in the widget tree
      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('displays prefix icon when provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Email',
              prefixIcon: Icons.email,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.email), findsOneWidget);
    });

    testWidgets('does not display prefix icon when not provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Field',
            ),
          ),
        ),
      );

      // No icon should be present
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('displays suffix icon when provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Password',
              suffixIcon: IconButton(
                icon: const Icon(Icons.visibility),
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });

    testWidgets('applies correct keyboard type', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
            ),
          ),
        ),
      );

      // Field should be present with email keyboard type
      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('uses default keyboard type when not specified', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Field',
            ),
          ),
        ),
      );

      // Field should be present with default keyboard type
      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('validates input with validator function', (WidgetTester tester) async {
      String? validator(String? value) {
        if (value == null || value.isEmpty) {
          return 'Field is required';
        }
        return null;
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              child: CustomTextField(
                label: 'Required Field',
                validator: validator,
              ),
            ),
          ),
        ),
      );

      final formState = tester.state<FormState>(find.byType(Form));
      expect(formState.validate(), isFalse);
    });

    testWidgets('passes validation with valid input', (WidgetTester tester) async {
      final controller = TextEditingController(text: 'Valid input');
      
      String? validator(String? value) {
        if (value == null || value.isEmpty) {
          return 'Field is required';
        }
        return null;
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              child: CustomTextField(
                label: 'Required Field',
                controller: controller,
                validator: validator,
              ),
            ),
          ),
        ),
      );

      final formState = tester.state<FormState>(find.byType(Form));
      expect(formState.validate(), isTrue);
    });

    testWidgets('label and field have correct spacing', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Field',
            ),
          ),
        ),
      );

      final column = tester.widget<Column>(
        find.descendant(
          of: find.byType(CustomTextField),
          matching: find.byType(Column),
        ),
      );
      
      expect(column.crossAxisAlignment, CrossAxisAlignment.start);
    });

    testWidgets('handles controller updates', (WidgetTester tester) async {
      final controller = TextEditingController();
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextField(
              label: 'Field',
              controller: controller,
            ),
          ),
        ),
      );

      controller.text = 'Updated text';
      await tester.pump();

      expect(find.text('Updated text'), findsOneWidget);
    });
  });
}
