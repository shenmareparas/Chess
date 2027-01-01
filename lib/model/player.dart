enum Player { player1, player2, random }

Player oppositePlayer(Player player) {
  return player == Player.player1 ? Player.player2 : Player.player1;
}
