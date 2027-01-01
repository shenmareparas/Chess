import '../../chess_piece.dart';
import 'move.dart';

class MoveRecord {
  Move move;
  ChessPiece? movedPiece;
  ChessPiece? takenPiece;
  ChessPiece? enPassantPiece;
  bool castled = false;
  bool promotion = false;
  ChessPieceType? promotionType;
  bool enPassant = false;

  MoveRecord(this.move, this.movedPiece, this.takenPiece, this.enPassantPiece);
}
