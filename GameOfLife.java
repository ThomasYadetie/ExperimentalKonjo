public class GameOfLife {
    /*
        Any live cell with fewer than two live neighbors dies as if caused by under-population.
        Any live cell with two or three live neighbors lives on to the next generation.
        Any live cell with more than three live neighbors dies, as if by over-population.
        Any dead cell with exactly three live neighbors becomes a live cell, as if by reproduction.
    */
    public static void main(String[] args) {
        int [][] test = {{0,1,0},{0,0,1},{1,1,1},{0,0,0}};
        gameOfLife(test);
        for(int i = 0; i < test.length; i++) {
            System.out.print("[");
            for(int j = 0; j < test[i].length; j++) {
                System.out.println(test[i][j]);
            }
            System.out.println("]");
        }

    }
    public static void gameOfLife(int[][] board) {
        int [][] retVal = board;
        for(int i = 0; i < board.length; i++) {
            for(int j = 0; j < board[i].length; j++) {
                int liveNeg = 0;
                //topleft
                if(i != 0 && j != 0) {
                    if(board[i-1][j-1] == 1) {
                        liveNeg++;
                    }
                }
                //top
                if(i != 0) {
                    if(board[i-1][j] == 1) {
                        liveNeg++;
                    }
                }
                //topright
                if(i != 0 && j != board[i].length-1) {
                    if(board[i-1][j+1] == 1) {
                        liveNeg++;
                    }
                }
                //left
                if(j != 0) {
                    if(board[i][j-1] == 0) {
                        liveNeg++;
                    }
                }                
                //right
                if(j != board[i].length-1) {
                    if(board[i][j+1] == 1) {
                        liveNeg++;
                    }
                }
                //leftBottom
                if(i != board.length-1 && j != 0) {
                    if(board[i+1][j-1] == 1) {
                        liveNeg++;
                    }
                }
                //rigtBottom
                if(i != board.length-1 && j != board[i].length-1) {
                    if(board[i+1][j+1] == 1 ) {
                        liveNeg++;
                    }
                }
                if(board[i][j] == 1) {
                    // Any live cell with fewer than two live neighbors dies as if caused by under-population.
                    // Any live cell with two or three live neighbors lives on to the next generation.
                    // Any live cell with more than three live neighbors dies, as if by over-population.
                    if(liveNeg < 2) {
                        retVal[i][j] = 0;
                    } else if(liveNeg == 2 || liveNeg == 3) {
                        retVal[i][j] = 1;
                    } else if(liveNeg > 3)
                    {
                        retVal[i][j] = 0;
                    }
                } else {
                    if(liveNeg == 3) {
                        retVal[i][j] = 1;
                    }
                }

            }
        }
        board = retVal;
    }
}
