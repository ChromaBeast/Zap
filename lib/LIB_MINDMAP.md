# Lib Mind Map

Auto-generated per-file mind map for the `lib/` folder. Descriptions are inferred from filenames and directory context; verify by opening the file for details.

## **(root)/**

- `lib/firebase_options.dart` — Implementation file (Dart)
- `lib/main.dart` — Implementation file (Dart)

## **app\bindings/**

- `lib/app/bindings/authenticated_session_binding.dart` — Binding / DI registration
- `lib/app/bindings/authenticated_transfer_workflow_adapters.dart` — Binding / DI registration

## **app\bootstrap/**

- `lib/app/bootstrap/bootstrap.dart` — Implementation file (Dart)
- `lib/app/bootstrap/zap_app.dart` — Implementation file (Dart)

## **app\providers/**

- `lib/app/providers/app_router.dart` — Provider / dependency provider
- `lib/app/providers/app_router.g.dart` — Generated file (build artifacts)
- `lib/app/providers/core_providers.dart` — Provider / dependency provider
- `lib/app/providers/core_providers.g.dart` — Generated file (build artifacts)
- `lib/app/providers/feature_providers.dart` — Provider / dependency provider
- `lib/app/providers/feature_providers.g.dart` — Generated file (build artifacts)
- `lib/app/providers/session_providers.dart` — Provider / dependency provider
- `lib/app/providers/session_providers.g.dart` — Generated file (build artifacts)

## **app\routes/**

- `lib/app/routes/app_routes.dart` — Routing / navigation setup
- `lib/app/routes/app_shell_navigation.dart` — Implementation file (Dart)

## **app\theme/**

- `lib/app/theme/app_color.dart` — Theme / styling definitions
- `lib/app/theme/app_theme.dart` — Theme / styling definitions
- `lib/app/theme/app_theme_button_styles.dart` — Theme / styling definitions
- `lib/app/theme/app_theme_components.dart` — Theme / styling definitions
- `lib/app/theme/app_theme_foundations.dart` — Theme / styling definitions
- `lib/app/theme/theme_settings_state.dart` — Theme / styling definitions

## **features\app_shell\bindings/**

- `lib/features/app_shell/bindings/app_shell_binding.dart` — Binding / DI registration

## **features\app_shell\controllers/**

- `lib/features/app_shell/controllers/main_shell_state.dart` — Controller: manages feature state and actions

## **features\app_shell\models/**

- `lib/features/app_shell/models/global_search_result.dart` — Data model (plain data structures)
- `lib/features/app_shell/models/nav_badge_state.dart` — Data model (plain data structures)
- `lib/features/app_shell/models/radar_filter_state.dart` — Data model (plain data structures)

## **features\app_shell\screens/**

- `lib/features/app_shell/screens/global_search_screen.dart` — Screen / Page UI
- `lib/features/app_shell/screens/home_screen.dart` — Screen / Page UI
- `lib/features/app_shell/screens/home_screen_warmup_placeholders.dart` — Screen / Page UI
- `lib/features/app_shell/screens/main_screen.dart` — Screen / Page UI
- `lib/features/app_shell/screens/radar_screen.dart` — Screen / Page UI
- `lib/features/app_shell/screens/radar_screen_components.dart` — Screen / Page UI
- `lib/features/app_shell/screens/radar_screen_filtering.dart` — Screen / Page UI

## **features\app_shell\services/**

- `lib/features/app_shell/services/global_search_service.dart` — Service: business logic or system integration

## **features\app_shell\widgets/**

- `lib/features/app_shell/widgets/first_transfer_card.dart` — UI Widget(s)
- `lib/features/app_shell/widgets/home_header.dart` — UI Widget(s)

## **features\auth\screens/**

- `lib/features/auth/screens/forgot_password_screen.dart` — Screen / Page UI
- `lib/features/auth/screens/login_screen.dart` — Screen / Page UI
- `lib/features/auth/screens/signup_screen.dart` — Screen / Page UI
- `lib/features/auth/screens/verify_email_screen.dart` — Screen / Page UI

## **features\auth\services\auth/**

- `lib/features/auth/services/auth/auth_service.dart` — Service: business logic or system integration

## **features\auth\utils/**

- `lib/features/auth/utils/auth_feedback_messages.dart` — Database layer / table definitions

## **features\auth\widgets/**

- `lib/features/auth/widgets/auth_shell.dart` — UI Widget(s)
- `lib/features/auth/widgets/auth_update_gate_screen.dart` — UI Widget(s)
- `lib/features/auth/widgets/auth_update_gate_state.dart` — UI Widget(s)
- `lib/features/auth/widgets/auth_wrapper.dart` — UI Widget(s)
- `lib/features/auth/widgets/verify_email_notice_card.dart` — UI Widget(s)

## **features\friends\bindings/**

- `lib/features/friends/bindings/friends_binding.dart` — Binding / DI registration

## **features\friends\controllers/**

- `lib/features/friends/controllers/friends_feature_state.dart` — Controller: manages feature state and actions
- `lib/features/friends/controllers/friends_feature_state_actions.dart` — Controller: manages feature state and actions
- `lib/features/friends/controllers/friends_feature_state_requests.dart` — Controller: manages feature state and actions
- `lib/features/friends/controllers/friends_feature_state_sharing.dart` — Controller: manages feature state and actions

## **features\friends\models/**

- `lib/features/friends/models/blocked_user.dart` — Data model (plain data structures)
- `lib/features/friends/models/friend_discovery_models.dart` — Data model (plain data structures)
- `lib/features/friends/models/friend_discovery_preferences.dart` — Data model (plain data structures)
- `lib/features/friends/models/friend_discovery_visibility.dart` — Data model (plain data structures)
- `lib/features/friends/models/friend_model.dart` — Data model (plain data structures)
- `lib/features/friends/models/friend_request_model.dart` — Data model (plain data structures)
- `lib/features/friends/models/friend_search_result.dart` — Data model (plain data structures)

## **features\friends\screens/**

- `lib/features/friends/screens/add_friend_screen.dart` — Screen / Page UI
- `lib/features/friends/screens/add_friend_screen_content.dart` — Screen / Page UI
- `lib/features/friends/screens/friends_screen.dart` — Screen / Page UI

## **features\friends\services\friends/**

- `lib/features/friends/services/friends/friends_service.dart` — Service: business logic or system integration

## **features\friends\services\friends\discovery/**

- `lib/features/friends/services/friends/discovery/friends_service_discovery.dart` — Service: business logic or system integration

## **features\friends\services\friends\lifecycle/**

- `lib/features/friends/services/friends/lifecycle/friends_service_lifecycle.dart` — Service: business logic or system integration

## **features\friends\services\friends\management/**

- `lib/features/friends/services/friends/management/friends_service_management.dart` — Service: business logic or system integration

## **features\friends\services\friends\presence/**

- `lib/features/friends/services/friends/presence/friends_service_presence.dart` — Service: business logic or system integration
- `lib/features/friends/services/friends/presence/friends_service_rtdb_sync.dart` — Service: business logic or system integration

## **features\friends\services\friends\profiles/**

- `lib/features/friends/services/friends/profiles/friends_service_profiles.dart` — Service: business logic or system integration

## **features\friends\services\friends\requests/**

- `lib/features/friends/services/friends/requests/friends_service_requests.dart` — Service: business logic or system integration

## **features\friends\services\friends\safety/**

- `lib/features/friends/services/friends/safety/friends_service_safety.dart` — Service: business logic or system integration

## **features\friends\services\friends\storage/**

- `lib/features/friends/services/friends/storage/friends_service_storage.dart` — Service: business logic or system integration

## **features\friends\widgets\states/**

- `lib/features/friends/widgets/states/friends_empty_state.dart` — UI Widget(s)

## **features\friends\widgets\tabs/**

- `lib/features/friends/widgets/tabs/friends_tab.dart` — UI Widget(s)
- `lib/features/friends/widgets/tabs/requests_tab.dart` — UI Widget(s)

## **features\friends\widgets\tiles/**

- `lib/features/friends/widgets/tiles/friend_list_tile.dart` — UI Widget(s)
- `lib/features/friends/widgets/tiles/friend_request_tile.dart` — UI Widget(s)
- `lib/features/friends/widgets/tiles/friend_tile_components.dart` — UI Widget(s)
- `lib/features/friends/widgets/tiles/outgoing_request_tile.dart` — UI Widget(s)

## **features\onboarding\screens/**

- `lib/features/onboarding/screens/onboarding_screen.dart` — Screen / Page UI

## **features\profile\controllers/**

- `lib/features/profile/controllers/profile_feature_state.dart` — Controller: manages feature state and actions

## **features\profile\screens/**

- `lib/features/profile/screens/account_data_screen.dart` — Screen / Page UI
- `lib/features/profile/screens/privacy_policy_screen.dart` — Screen / Page UI
- `lib/features/profile/screens/profile_screen.dart` — Screen / Page UI
- `lib/features/profile/screens/profile_screen_actions.dart` — Screen / Page UI
- `lib/features/profile/screens/settings_screen.dart` — Screen / Page UI
- `lib/features/profile/screens/settings_screen_cards.dart` — Screen / Page UI
- `lib/features/profile/screens/setup_checklist_screen.dart` — Screen / Page UI

## **features\profile\services/**

- `lib/features/profile/services/account_deletion_service.dart` — Service: business logic or system integration
- `lib/features/profile/services/user_data_export_service.dart` — Service: business logic or system integration

## **features\profile\utils/**

- `lib/features/profile/utils/support_actions.dart` — Implementation file (Dart)

## **features\profile\widgets\dialogs/**

- `lib/features/profile/widgets/dialogs/account_deletion_confirm_dialog.dart` — UI Widget(s)
- `lib/features/profile/widgets/dialogs/edit_name_dialog.dart` — UI Widget(s)

## **features\profile\widgets\display/**

- `lib/features/profile/widgets/display/profile_header.dart` — UI Widget(s)
- `lib/features/profile/widgets/display/profile_stats_row.dart` — UI Widget(s)
- `lib/features/profile/widgets/display/storage_card.dart` — UI Widget(s)

## **features\profile\widgets\settings/**

- `lib/features/profile/widgets/settings/app_color_tile.dart` — UI Widget(s)
- `lib/features/profile/widgets/settings/settings_choice_tile.dart` — UI Widget(s)
- `lib/features/profile/widgets/settings/settings_tile.dart` — UI Widget(s)
- `lib/features/profile/widgets/settings/setup_checklist_tiles.dart` — UI Widget(s)
- `lib/features/profile/widgets/settings/theme_toggle_tile.dart` — UI Widget(s)

## **features\profile\widgets\sheets/**

- `lib/features/profile/widgets/sheets/data_storage_sheet.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/help_support_sheet.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/my_device_tile.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/my_devices_sheet.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/notification_settings_sheet.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/notification_settings_sheet_actions.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/notification_settings_sheet_status.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/notification_settings_sheet_widgets.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/personal_automation_sheet.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/personal_automation_sheet_tiles.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/privacy_discovery_sheet.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/privacy_discovery_sheet_tiles.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/profile_sheet_action_tile.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/profile_sheet_scaffold.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/receive_defaults_sheet.dart` — UI Widget(s)
- `lib/features/profile/widgets/sheets/receive_defaults_sheet_cards.dart` — UI Widget(s)

## **features\transfers\file_selection\models/**

- `lib/features/transfers/file_selection/models/selection_models.dart` — Data model (plain data structures)

## **features\transfers\file_selection\screens/**

- `lib/features/transfers/file_selection/screens/file_selection_screen.dart` — Screen / Page UI

## **features\transfers\file_selection\widgets/**

- `lib/features/transfers/file_selection/widgets/add_files_zone.dart` — UI Widget(s)
- `lib/features/transfers/file_selection/widgets/category_chips_row.dart` — UI Widget(s)
- `lib/features/transfers/file_selection/widgets/file_selection_composer_summary.dart` — UI Widget(s)
- `lib/features/transfers/file_selection/widgets/scheduled_queue_sheet.dart` — UI Widget(s)
- `lib/features/transfers/file_selection/widgets/scheduled_send_sheet.dart` — UI Widget(s)
- `lib/features/transfers/file_selection/widgets/scheduled_send_sheet_parts.dart` — UI Widget(s)
- `lib/features/transfers/file_selection/widgets/scheduled_send_targets.dart` — UI Widget(s)
- `lib/features/transfers/file_selection/widgets/selected_files_list.dart` — UI Widget(s)
- `lib/features/transfers/file_selection/widgets/selected_files_list_parts.dart` — UI Widget(s)
- `lib/features/transfers/file_selection/widgets/transfer_action_buttons.dart` — UI Widget(s)

## **features\transfers\friend_share\bindings/**

- `lib/features/transfers/friend_share/bindings/friend_share_binding.dart` — Binding / DI registration

## **features\transfers\friend_share\controllers/**

- `lib/features/transfers/friend_share/controllers/friend_share_workflow.dart` — Controller: manages feature state and actions

## **features\transfers\friend_share\controllers\mixins/**

- `lib/features/transfers/friend_share/controllers/mixins/friend_share_preflight.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_queue.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_receiver_handler.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_receiver_logic.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_receiver_progress.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_receiver_progress_terminal.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_receiver_prompt.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_recovery.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_sender_batch.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_sender_batch_failure.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_sender_batch_setup.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_sender_batch_support.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_sender_connection.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_sender_logic.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_sender_single.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_sender_single_failure_support.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_sender_single_support.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_webrtc.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_webrtc_terminal.dart` — Controller: manages feature state and actions
- `lib/features/transfers/friend_share/controllers/mixins/friend_share_workflow_impl.dart` — Controller: manages feature state and actions

## **features\transfers\friend_share\models/**

- `lib/features/transfers/friend_share/models/friend_share_models.dart` — Data model (plain data structures)

## **features\transfers\friend_share\services/**

- `lib/features/transfers/friend_share/services/friend_share_runtime_service.dart` — Service: business logic or system integration

## **features\transfers\friend_share\utils/**

- `lib/features/transfers/friend_share/utils/friend_share_helpers.dart` — Implementation file (Dart)

## **features\transfers\history\bindings/**

- `lib/features/transfers/history/bindings/history_binding.dart` — Binding / DI registration

## **features\transfers\history\controllers/**

- `lib/features/transfers/history/controllers/history_feature_state.dart` — Controller: manages feature state and actions
- `lib/features/transfers/history/controllers/history_feature_state_activity.dart` — Controller: manages feature state and actions
- `lib/features/transfers/history/controllers/history_feature_state_resend.dart` — Controller: manages feature state and actions

## **features\transfers\history\models/**

- `lib/features/transfers/history/models/history_activity_preview_entry.dart` — Data model (plain data structures)
- `lib/features/transfers/history/models/history_filter_models.dart` — Data model (plain data structures)
- `lib/features/transfers/history/models/transfer_proof_export.dart` — Data model (plain data structures)

## **features\transfers\history\screens/**

- `lib/features/transfers/history/screens/history_screen.dart` — Screen / Page UI

## **features\transfers\history\widgets/**

- `lib/features/transfers/history/widgets/history_batch_item_widget.dart` — UI Widget(s)
- `lib/features/transfers/history/widgets/history_header.dart` — UI Widget(s)
- `lib/features/transfers/history/widgets/history_item_widget.dart` — UI Widget(s)
- `lib/features/transfers/history/widgets/history_item_widget_parts.dart` — UI Widget(s)
- `lib/features/transfers/history/widgets/history_timeline_list.dart` — UI Widget(s)
- `lib/features/transfers/history/widgets/history_timeline_list_rows.dart` — UI Widget(s)
- `lib/features/transfers/history/widgets/transfer_proof_sheet.dart` — UI Widget(s)
- `lib/features/transfers/history/widgets/transfer_proof_sheet_components.dart` — UI Widget(s)

## **features\transfers\local_share\controllers/**

- `lib/features/transfers/local_share/controllers/local_share_workflow.dart` — Controller: manages feature state and actions

## **features\transfers\local_share\controllers\mixins/**

- `lib/features/transfers/local_share/controllers/mixins/local_share_receiver_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/local_share/controllers/mixins/local_share_sender_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/local_share/controllers/mixins/local_share_state_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/local_share/controllers/mixins/local_share_webrtc_mixin.dart` — Controller: manages feature state and actions

## **features\transfers\qr_share\screens/**

- `lib/features/transfers/qr_share/screens/scan_screen.dart` — Screen / Page UI
- `lib/features/transfers/qr_share/screens/show_qr_screen.dart` — Screen / Page UI
- `lib/features/transfers/qr_share/screens/show_qr_screen_content.dart` — Screen / Page UI

## **features\transfers\qr_share\services/**

- `lib/features/transfers/qr_share/services/qr_module_manager.dart` — Service: business logic or system integration
- `lib/features/transfers/qr_share/services/qr_module_manager_models.dart` — Service: business logic or system integration

## **features\transfers\qr_share\services\scanner/**

- `lib/features/transfers/qr_share/services/scanner/qr_module_manager_scanner.dart` — Service: business logic or system integration

## **features\transfers\qr_share\services\ui/**

- `lib/features/transfers/qr_share/services/ui/qr_module_manager_ui.dart` — Service: business logic or system integration

## **features\transfers\remote_share\bindings/**

- `lib/features/transfers/remote_share/bindings/remote_share_binding.dart` — Binding / DI registration

## **features\transfers\remote_share\controllers/**

- `lib/features/transfers/remote_share/controllers/remote_share_workflow.dart` — Controller: manages feature state and actions

## **features\transfers\remote_share\controllers\mixins/**

- `lib/features/transfers/remote_share/controllers/mixins/remote_share_device_send_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_dialog_helpers.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_dialogs_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_direct_transfer_batch.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_direct_transfer_batch_entries.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_direct_transfer_batch_runtime.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_direct_transfer_failure.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_direct_transfer_helpers.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_direct_transfer_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_direct_transfer_retry.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_direct_transfer_setup.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_external_share_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_friend_dialog_helper.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_friend_send_actions.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_friend_send_failure.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_friend_send_lookup_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_friend_send_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_friend_send_transfer_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_nudge_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_picker_file_selection.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_picker_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_picker_recent.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_picker_target_flow.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_preflight_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_recovery_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_recovery_retry.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_request_accept.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_request_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_state_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_transfer_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_webrtc_accept.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_webrtc_mixin.dart` — Controller: manages feature state and actions
- `lib/features/transfers/remote_share/controllers/mixins/remote_share_webrtc_terminal.dart` — Controller: manages feature state and actions

## **features\transfers\remote_share\widgets/**

- `lib/features/transfers/remote_share/widgets/send_target_picker_sheet.dart` — UI Widget(s)
- `lib/features/transfers/remote_share/widgets/send_target_picker_sheet_avatars.dart` — UI Widget(s)
- `lib/features/transfers/remote_share/widgets/send_target_picker_sheet_presets.dart` — UI Widget(s)
- `lib/features/transfers/remote_share/widgets/send_target_picker_sheet_target_tiles.dart` — UI Widget(s)
- `lib/features/transfers/remote_share/widgets/send_target_picker_sheet_tiles.dart` — UI Widget(s)

## **features\transfers\shared\services/**

- `lib/features/transfers/shared/services/lan_connection_pool.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/lan_direct_transport_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/lan_direct_transport_service_receive.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/lan_direct_transport_service_socket.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/lan_direct_transport_service_transfers.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/lan_discovery_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/nearby_native_transport_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/nearby_native_transport_service_completion.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/nearby_native_transport_service_connection.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/nearby_native_transport_service_incoming_accept.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/nearby_native_transport_service_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/nearby_native_transport_service_payload.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/nearby_native_transport_service_peers.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/nearby_native_transport_service_persistence.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/nearby_native_transport_service_transfer_updates.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/smart_transfer_coordinator.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/smart_transfer_gateways.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/smart_transfer_route_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/smart_transfer_route_planner.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer_workflow_warmup_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\networking\discovery/**

- `lib/features/transfers/shared/services/networking/discovery/discovery_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/discovery/discovery_service_nearby.dart` — Service: business logic or system integration

## **features\transfers\shared\services\networking\offline_nearby/**

- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_availability.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_discovery.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_discovery_presence.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_discovery_socket.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_http_request.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_internal_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_matching.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_peer.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_readiness.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_receive.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_receive_finalize.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_receive_paths.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_receive_secure.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_receive_upload.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_recovery.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_secure_upload.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_security_client.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_security_crypto.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_security_dialogs.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_security_identity.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_send.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_send_support.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_server.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service_lifecycle.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_transfers.dart` — Service: business logic or system integration

## **features\transfers\shared\services\networking\webrtc/**

- `lib/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart` — Service: business logic or system integration

## **features\transfers\shared\services\networking\webrtc\connection/**

- `lib/features/transfers/shared/services/networking/webrtc/connection/webrtc_connection_cleanup.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/connection/webrtc_connection_diagnostics.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/connection/webrtc_connection_diagnostics_helpers.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/connection/webrtc_connection_handler.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/connection/webrtc_connection_handler_connect.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/connection/webrtc_connection_handler_connect_helpers.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/connection/webrtc_connection_handler_data.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/connection/webrtc_connection_handler_init.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/connection/webrtc_connection_handler_utils.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/connection/webrtc_connection_handler_wait.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/connection/webrtc_connection_lifecycle.dart` — Service: business logic or system integration

## **features\transfers\shared\services\networking\webrtc\models/**

- `lib/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_admission.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_admission_policy.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_admission_registry.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_session.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_session_store.dart` — Service: business logic or system integration

## **features\transfers\shared\services\networking\webrtc\signaling/**

- `lib/features/transfers/shared/services/networking/webrtc/signaling/webrtc_incoming_candidate_router.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/signaling/webrtc_session_validation.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/signaling/webrtc_signaling_handler.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/signaling/webrtc_signaling_handler_candidates.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/signaling/webrtc_signaling_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/signaling/webrtc_signaling_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\networking\webrtc\state/**

- `lib/features/transfers/shared/services/networking/webrtc/state/webrtc_manager_connection_state.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/state/webrtc_manager_listeners.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/state/webrtc_manager_rtc_configuration.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/state/webrtc_manager_transfer_state.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/state/webrtc_manager_turn_configuration_refresh.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/state/webrtc_transfer_coordinator.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/state/webrtc_transfer_logging.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/state/webrtc_transfer_logging_pretty.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/state/webrtc_transfer_session_state.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/state/webrtc_transfer_slot.dart` — Service: business logic or system integration

## **features\transfers\shared\services\networking\webrtc\transfer/**

- `lib/features/transfers/shared/services/networking/webrtc/transfer/webrtc_transfer_crypto.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/transfer/webrtc_transfer_crypto_helpers.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/transfer/webrtc_transfer_receiver.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/transfer/webrtc_transfer_receiver_cancel.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/transfer/webrtc_transfer_receiver_control.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/transfer/webrtc_transfer_receiver_disk.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/transfer/webrtc_transfer_receiver_history.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/transfer/webrtc_transfer_receiver_paths.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/transfer/webrtc_transfer_sender.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/transfer/webrtc_transfer_sender_flow_control.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/networking/webrtc/transfer/webrtc_transfer_sender_history.dart` — Service: business logic or system integration

## **features\transfers\shared\services\networking\webrtc\turn/**

- `lib/features/transfers/shared/services/networking/webrtc/turn/turn_credentials_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\notification/**

- `lib/features/transfers/shared/services/notification/notification_payload.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/notification_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\notification\service/**

- `lib/features/transfers/shared/services/notification/service/notification_service_display.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_display_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_display_models_base.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_icon_factory.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_init.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_live_updates.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_message_data.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_permissions.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_preferences.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_preferences_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_token.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_transfer_action_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_transfer_animation.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_transfer_notifications.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/notification/service/notification_service_transfer_request_actions.dart` — Service: business logic or system integration

## **features\transfers\shared\services\share/**

- `lib/features/transfers/shared/services/share/share_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\targets/**

- `lib/features/transfers/shared/services/targets/send_schedule_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/targets/send_schedule_preset_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/targets/send_target_preferences_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/targets/send_target_preferences_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/targets/send_target_preferences_sorting.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer/**

- `lib/features/transfers/shared/services/transfer/transfer_feature_flags_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/transfer_feature_flags_snapshot.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\admission/**

- `lib/features/transfers/shared/services/transfer/admission/transfer_admission_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\automation/**

- `lib/features/transfers/shared/services/transfer/automation/transfer_automation_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/automation/transfer_automation_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/automation/transfer_automation_service_plan.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/automation/transfer_automation_service_queue.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/automation/transfer_automation_service_rules.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/automation/transfer_automation_service_storage.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\direct/**

- `lib/features/transfers/shared/services/transfer/direct/direct_transfer_connection_support.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/direct/direct_transfer_route_planner.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/direct/direct_transfer_service_internal.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/direct/direct_transfer_service_internal_connect.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\feedback/**

- `lib/features/transfers/shared/services/transfer/feedback/transfer_feedback_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\history/**

- `lib/features/transfers/shared/services/transfer/history/transfer_history_metadata_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\models/**

- `lib/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/models/transfer_runtime_models_constants.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/models/transfer_runtime_models_labels.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/models/transfer_runtime_models_progress.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/models/transfer_runtime_models_session.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/models/transfer_runtime_models_snapshot.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\orchestration/**

- `lib/features/transfers/shared/services/transfer/orchestration/transfer_orchestration_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\pipeline/**

- `lib/features/transfers/shared/services/transfer/pipeline/transfer_pipeline.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\progress/**

- `lib/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/progress/transfer_progress_service_lifecycle.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/progress/transfer_progress_service_runtime_persistence.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/progress/transfer_progress_service_runtime_watch.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/progress/transfer_progress_service_watch.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\receive/**

- `lib/features/transfers/shared/services/transfer/receive/receive_preferences_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\recovery/**

- `lib/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\requests/**

- `lib/features/transfers/shared/services/transfer/requests/transfer_request_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/requests/transfer_request_payloads.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/requests/transfer_request_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/requests/transfer_request_service_rate_limit.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/requests/transfer_request_service_requests.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/requests/transfer_request_service_utils.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\session/**

- `lib/features/transfers/shared/services/transfer/session/transfer_session_reservation_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/session/transfer_session_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\state/**

- `lib/features/transfers/shared/services/transfer/state/transfer_state_manager.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\telemetry/**

- `lib/features/transfers/shared/services/transfer/telemetry/transfer_diagnostics_policy.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\transport/**

- `lib/features/transfers/shared/services/transfer/transport/auto_transfer_orchestrator.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/transport/smart_transfer_transport_adapters.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/transport/transfer_route_quality_cache.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/transport/transfer_transport.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/transport/transport_transfer_support.dart` — Service: business logic or system integration

## **features\transfers\shared\services\transfer\workflow/**

- `lib/features/transfers/shared/services/transfer/workflow/incoming_transfer_workflow_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/workflow/remote_send_workflow_service.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/workflow/transfer_workflow_models.dart` — Service: business logic or system integration
- `lib/features/transfers/shared/services/transfer/workflow/transfer_workflow_models_types.dart` — Service: business logic or system integration

## **features\transfers\shared\widgets\discovery/**

- `lib/features/transfers/shared/widgets/discovery/discovery_mode_banner.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/discovery/discovery_mode_banner_recovery.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/discovery/discovery_mode_selector.dart` — UI Widget(s)

## **features\transfers\shared\widgets\sections/**

- `lib/features/transfers/shared/widgets/sections/action_buttons_section.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/action_buttons_section_chip.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/action_buttons_sheet.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/action_buttons_sheet_recovery.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/action_option_tile.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/active_transfers_section.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/device_picker_section.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/device_picker_section_avatars.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/device_picker_section_support.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/device_picker_section_tiles.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/past_activity_section.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/transfer_diagnostics_section.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/transfer_diagnostics_section_lan_parts.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/sections/transfer_diagnostics_section_parts.dart` — UI Widget(s)

## **features\transfers\shared\widgets\transfer/**

- `lib/features/transfers/shared/widgets/transfer/transfer_progress_item.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/transfer/transfer_progress_item_content.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/transfer/transfer_progress_item_footer.dart` — UI Widget(s)
- `lib/features/transfers/shared/widgets/transfer/transfer_progress_item_recovery.dart` — UI Widget(s)

## **l10n/**

- `lib/l10n/app_en.arb` — File
- `lib/l10n/app_hi.arb` — File
- `lib/l10n/app_localizations.dart` — Implementation file (Dart)
- `lib/l10n/app_localizations_en.dart` — Implementation file (Dart)
- `lib/l10n/app_localizations_hi.dart` — Implementation file (Dart)

## **shared\database/**

- `lib/shared/database/database.dart` — Database layer / table definitions
- `lib/shared/database/database.g.dart` — Generated file (build artifacts)

## **shared\database\connection/**

- `lib/shared/database/connection/connection.dart` — Database layer / table definitions
- `lib/shared/database/connection/native.dart` — Database layer / table definitions
- `lib/shared/database/connection/unsupported.dart` — Database layer / table definitions
- `lib/shared/database/connection/web.dart` — Database layer / table definitions

## **shared\database\tables/**

- `lib/shared/database/tables/friend_tables.dart` — Database layer / table definitions
- `lib/shared/database/tables/lan_discovery_tables.dart` — Database layer / table definitions

## **shared\models/**

- `lib/shared/models/active_transfer.dart` — Data model (plain data structures)
- `lib/shared/models/compatibility_models.dart` — Data model (plain data structures)
- `lib/shared/models/device_model.dart` — Data model (plain data structures)
- `lib/shared/models/play_store_validation_models.dart` — Data model (plain data structures)
- `lib/shared/models/realtime_presence_models.dart` — Data model (plain data structures)
- `lib/shared/models/shareable_file.dart` — Data model (plain data structures)
- `lib/shared/models/transfer_ui_phase.dart` — Data model (plain data structures)

## **shared\repositories/**

- `lib/shared/repositories/device_repository.dart` — Repository: data access

## **shared\services\device/**

- `lib/shared/services/device/device_service.dart` — Service: business logic or system integration
- `lib/shared/services/device/device_service_network_context.dart` — Service: business logic or system integration
- `lib/shared/services/device/device_service_presence.dart` — Service: business logic or system integration
- `lib/shared/services/device/device_service_registration.dart` — Service: business logic or system integration
- `lib/shared/services/device/device_service_utils.dart` — Service: business logic or system integration

## **shared\services\firebase/**

- `lib/shared/services/firebase/firebase_service_manager.dart` — Service: business logic or system integration
- `lib/shared/services/firebase/functions_auth_guard.dart` — Service: business logic or system integration

## **shared\services\system\app_update/**

- `lib/shared/services/system/app_update/app_update_action_executor.dart` — Service: business logic or system integration
- `lib/shared/services/system/app_update/app_update_config_source.dart` — Service: business logic or system integration
- `lib/shared/services/system/app_update/app_update_coordinator.dart` — Service: business logic or system integration
- `lib/shared/services/system/app_update/app_update_models.dart` — Service: business logic or system integration
- `lib/shared/services/system/app_update/app_update_service.dart` — Service: business logic or system integration
- `lib/shared/services/system/app_update/app_update_version.dart` — Service: business logic or system integration

## **shared\services\system\error/**

- `lib/shared/services/system/error/error_feedback.dart` — Service: business logic or system integration

## **shared\services\system\history/**

- `lib/shared/services/system/history/history_file_actions_service.dart` — Service: business logic or system integration
- `lib/shared/services/system/history/history_presentation.dart` — Service: business logic or system integration
- `lib/shared/services/system/history/history_service.dart` — Service: business logic or system integration

## **shared\services\system\locale/**

- `lib/shared/services/system/locale/locale_service.dart` — Service: business logic or system integration

## **shared\services\system\network/**

- `lib/shared/services/system/network/local_network_platform_service.dart` — Service: business logic or system integration

## **shared\services\system\onboarding/**

- `lib/shared/services/system/onboarding/onboarding_service.dart` — Service: business logic or system integration

## **shared\services\system\permission\service/**

- `lib/shared/services/system/permission/service/permission_service.dart` — Service: business logic or system integration

## **shared\services\system\shorebird/**

- `lib/shared/services/system/shorebird/app_restart.dart` — Service: business logic or system integration
- `lib/shared/services/system/shorebird/app_restart_io.dart` — Service: business logic or system integration
- `lib/shared/services/system/shorebird/app_restart_stub.dart` — Service: business logic or system integration
- `lib/shared/services/system/shorebird/shorebird_service.dart` — Service: business logic or system integration
- `lib/shared/services/system/shorebird/shorebird_update_result.dart` — Service: business logic or system integration

## **shared\services\system\storage/**

- `lib/shared/services/system/storage/encrypted_local_storage_service.dart` — Service: business logic or system integration
- `lib/shared/services/system/storage/secure_storage_service.dart` — Service: business logic or system integration
- `lib/shared/services/system/storage/sensitive_data_cipher_service.dart` — Service: business logic or system integration
- `lib/shared/services/system/storage/storage_health_service.dart` — Service: business logic or system integration

## **shared\state/**

- `lib/shared/state/app_runtime.dart` — Implementation file (Dart)

## **shared\utils/**

- `lib/shared/utils/asset_directory.dart` — Implementation file (Dart)
- `lib/shared/utils/capability_detector.dart` — Implementation file (Dart)
- `lib/shared/utils/compression_utils.dart` — Utility helpers
- `lib/shared/utils/download_directory.dart` — Implementation file (Dart)
- `lib/shared/utils/file_size_formatter.dart` — Implementation file (Dart)
- `lib/shared/utils/platform_detector.dart` — Implementation file (Dart)
- `lib/shared/utils/platform_file_dedupe.dart` — Implementation file (Dart)
- `lib/shared/utils/transfer_checksum.dart` — Implementation file (Dart)
- `lib/shared/utils/transfer_string_utils.dart` — Utility helpers
- `lib/shared/utils/web_file_saver.dart` — Implementation file (Dart)
- `lib/shared/utils/web_file_saver_io.dart` — Implementation file (Dart)
- `lib/shared/utils/web_file_saver_web.dart` — Implementation file (Dart)

## **shared\widgets\accessibility/**

- `lib/shared/widgets/accessibility/accessible_icon_button.dart` — UI Widget(s)

## **shared\widgets\dialogs/**

- `lib/shared/widgets/dialogs/app_confirm_dialog.dart` — UI Widget(s)
- `lib/shared/widgets/dialogs/app_dialog.dart` — UI Widget(s)
- `lib/shared/widgets/dialogs/transfer_accept_dialog.dart` — UI Widget(s)
- `lib/shared/widgets/dialogs/transfer_accept_dialog_destination_card.dart` — UI Widget(s)
- `lib/shared/widgets/dialogs/transfer_accept_dialog_file_tile.dart` — UI Widget(s)
- `lib/shared/widgets/dialogs/transfer_accept_dialog_models.dart` — UI Widget(s)
- `lib/shared/widgets/dialogs/transfer_accept_dialog_sections.dart` — UI Widget(s)
- `lib/shared/widgets/dialogs/transfer_accept_dialog_summary_card.dart` — UI Widget(s)

## **shared\widgets\feedback/**

- `lib/shared/widgets/feedback/app_loading.dart` — UI Widget(s)
- `lib/shared/widgets/feedback/app_toast.dart` — UI Widget(s)
- `lib/shared/widgets/feedback/empty_state_widget.dart` — UI Widget(s)

## **shared\widgets\forms/**

- `lib/shared/widgets/forms/custom_button.dart` — UI Widget(s)
- `lib/shared/widgets/forms/custom_text_field.dart` — UI Widget(s)

## **shared\widgets\identity/**

- `lib/shared/widgets/identity/deterministic_avatar.dart` — UI Widget(s)

## **shared\widgets\surfaces/**

- `lib/shared/widgets/surfaces/app_card.dart` — UI Widget(s)
- `lib/shared/widgets/surfaces/app_screen_background.dart` — UI Widget(s)
- `lib/shared/widgets/surfaces/custom_app_bar.dart` — UI Widget(s)
- `lib/shared/widgets/surfaces/responsive_content.dart` — UI Widget(s)
- `lib/shared/widgets/surfaces/section_header.dart` — UI Widget(s)

