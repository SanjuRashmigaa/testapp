import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/help_request.dart';
import '../providers/helpria_controller.dart';
import '../utils/validators.dart';

Future<void> showOfferHelpSheet({
  required BuildContext context,
  required HelpriaController controller,
  required HelpRequest request,
}) {
  final formKey = GlobalKey<FormState>();
  final messageController = TextEditingController();
  final messenger = ScaffoldMessenger.of(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.of(sheetContext).viewInsets.bottom + 24,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Offer Help',
                style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Let ${request.requesterName} know how you can help with "${request.title}".',
                style: Theme.of(sheetContext).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('offer-message-field'),
                controller: messageController,
                maxLines: 3,
                maxLength: AppConstants.maxOfferMessageLength,
                validator: Validators.validateOfferMessage,
                decoration: const InputDecoration(
                  labelText: 'Your message',
                  hintText: 'e.g., I can drop by around 6 PM on my way home.',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('send-offer-button'),
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  await controller.submitOffer(
                    requestId: request.id,
                    message: messageController.text,
                  );
                  if (sheetContext.mounted) {
                    Navigator.pop(sheetContext);
                  }
                  messenger
                    ..clearSnackBars()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Your offer to help has been sent!'),
                      ),
                    );
                },
                icon: const Icon(Icons.volunteer_activism_rounded),
                label: const Text('Send Offer'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
