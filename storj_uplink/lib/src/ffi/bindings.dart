import 'bindings_base.dart';
import 'bindings_storage.dart';
import 'bindings_advanced.dart';
import 'bindings_edge.dart';

export 'bindings_base.dart'
    show UplinkMoveObjectOptions, UplinkUploadObjectMetadataOptions, UplinkCopyObjectOptions;

class UplinkBindings extends UplinkBindingsBase
    with StorageBindings, AdvancedBindings, EdgeBindings {
  UplinkBindings(super.lib);
}
