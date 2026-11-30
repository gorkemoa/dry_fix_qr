import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/responsive/size_tokens.dart';
import '../../../core/widgets/dp_symbol.dart';
import '../../../models/history_model.dart' as model;
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/history_reason.dart';

class HistoryItem extends StatefulWidget {
  final model.HistoryItem item;

  const HistoryItem({super.key, required this.item});

  @override
  State<HistoryItem> createState() => _HistoryItemState();
}

class _HistoryItemState extends State<HistoryItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    bool isCredit = widget.item.direction == 'credit';
    final info = historyReasonInfo(widget.item.reason, widget.item.note);
    final iconColor = info.color;
    final iconBackgroundColor = iconColor.withValues(alpha: 0.15);

    return Container(
      margin: EdgeInsets.only(bottom: SizeTokens.p12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(SizeTokens.r20),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      // ExpansionTile dokunma efektini görünür kılmak için kendi Material'ı.
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(SizeTokens.r20),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            onExpansionChanged: (value) {
              setState(() {
                _isExpanded = value;
              });
            },
            tilePadding: EdgeInsets.symmetric(
              horizontal: SizeTokens.p16,
              vertical: SizeTokens.p8,
            ),
            trailing: Icon(
              _isExpanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              color: AppColors.gray,
            ),
            title: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(SizeTokens.p10),
                  decoration: BoxDecoration(
                    color: iconBackgroundColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    info.icon,
                    color: iconColor,
                    size: SizeTokens.p24,
                  ),
                ),
                SizedBox(width: SizeTokens.p16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        info.title,
                        style: TextStyle(
                          fontSize: SizeTokens.f16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkBlue,
                        ),
                      ),
                      SizedBox(height: SizeTokens.p2),
                      Text(
                        DateFormatter.toTurkish(widget.item.createdAt),
                        style: TextStyle(
                          fontSize: SizeTokens.f12,
                          color: AppColors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  SizeTokens.p16,
                  0,
                  SizeTokens.p16,
                  SizeTokens.p16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 1),
                    SizedBox(height: SizeTokens.p16),
                    _buildDetailRow("İşlem No", "#${widget.item.id}"),
                    SizedBox(height: SizeTokens.p12),
                    _buildDetailRow(
                      "Tam Tarih",
                      DateFormatter.toTurkish(widget.item.createdAt),
                    ),
                    SizedBox(height: SizeTokens.p12),
                    _buildDetailRow(
                      "İşlem Tipi",
                      isCredit ? "Yükleme (Kazanç)" : "Harcama",
                    ),
                    SizedBox(height: SizeTokens.p12),
                    _buildDetailRow("İşlem Nedeni", info.reasonText),
                    SizedBox(height: SizeTokens.p12),
                    _buildDetailRowWidget(
                      "Miktar",
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "${isCredit ? '+' : '-'}${widget.item.tokenAmount} ",
                            style: TextStyle(
                              fontSize: SizeTokens.f12,
                              color: isCredit ? Colors.green : Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          DpSymbol(
                            size: SizeTokens.p20,
                            color: isCredit ? Colors.green : Colors.red,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: SizeTokens.p12),
                    _buildDetailRow("Açıklama", widget.item.note),
                    if (widget.item.orderId != null) ...[
                      SizedBox(height: SizeTokens.p12),
                      _buildDetailRow(
                        "Kazandıklarım No",
                        "#${widget.item.orderId}",
                      ),
                    ],
                    if (_shouldShowQrDetails(widget.item)) ...[
                      SizedBox(height: SizeTokens.p16),
                      Container(
                        padding: EdgeInsets.all(SizeTokens.p12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(SizeTokens.r12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: SizeTokens.p50,
                              height: SizeTokens.p50,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(
                                  SizeTokens.r8,
                                ),
                                border: Border.all(
                                  // ignore: deprecated_member_use
                                  color: AppColors.gray.withOpacity(0.1),
                                ),
                                image: DecorationImage(
                                  image: NetworkImage(
                                    widget.item.qr!.product!.image,
                                  ),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            SizedBox(width: SizeTokens.p12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.item.qr!.product!.name,
                                    style: TextStyle(
                                      fontSize: SizeTokens.f13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.darkBlue,
                                    ),
                                  ),
                                  Text(
                                    "Ürün Kodu: ${widget.item.qr!.code}",
                                    style: TextStyle(
                                      fontSize: SizeTokens.f11,
                                      color: AppColors.gray,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRowWidget(String label, Widget valueWidget) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontSize: SizeTokens.f12,
              color: AppColors.gray,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Align(alignment: Alignment.centerRight, child: valueWidget),
        ),
      ],
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isValueColored = false,
    bool isCredit = false,
  }) {
    return _buildDetailRowWidget(
      label,
      Text(
        value,
        textAlign: TextAlign.end,
        style: TextStyle(
          fontSize: SizeTokens.f12,
          color: isValueColored
              ? (isCredit ? Colors.green : Colors.red)
              : AppColors.darkBlue,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  bool _shouldShowQrDetails(model.HistoryItem item) {
    return item.reason == 'qr_scan' && item.qr?.product != null;
  }
}
