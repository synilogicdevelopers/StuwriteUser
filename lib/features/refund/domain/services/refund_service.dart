import 'package:stuwrite_user/features/refund/domain/repositories/refund_repository_interface.dart';
import 'package:stuwrite_user/features/refund/domain/services/refund_service_interface.dart';
import 'package:image_picker/image_picker.dart';

class RefundService implements RefundServiceInterface{
  RefundRepositoryInterface refundRepositoryInterface;
  RefundService({required this.refundRepositoryInterface});

  @override
  Future getRefundInfo(int? orderDetailsId) async{
    return await refundRepositoryInterface.getRefundInfo(orderDetailsId);
  }

  @override
  Future getRefundResult(int? orderDetailsId) async{
    return refundRepositoryInterface.getRefundResult(orderDetailsId);
  }

  @override
  Future refundRequest(int? orderDetailsId, double? amount, String refundReason, List<XFile?> file, {String refundType = 'refund'}) async{
    return await refundRepositoryInterface.refundRequest(orderDetailsId, amount, refundReason, file, refundType: refundType);
  }

}