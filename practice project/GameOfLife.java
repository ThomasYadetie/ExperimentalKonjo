public class GameOfLife {
    /*
        Any live cell with fewer than two live neighbors dies as if caused by under-population.
        Any live cell with two or three live neighbors lives on to the next generation.
        Any live cell with more than three live neighbors dies, as if by over-population.
        Any dead cell with exactly three live neighbors becomes a live cell, as if by reproduction.
    */
    public static void main(String[] args) {
        // Initialize test board with 1s and 0s
        int [][] test = {{1,0,1, 1, 0},{1,0,1,0,1},{0,1,1,1,1},{0,1,0,1,0}};
        printBoard(test);
        /*
        int [][] aa = gameOfLife(test);
        printBoard(aa);
        int [][] aa1 = gameOfLife(aa);
        printBoard(aa1);
        int [][] a2 = gameOfLife(aa1);
        printBoard(a2);
        int [][] a3 = gameOfLife(a2);
        printBoard(a3);
        */
        // Number of generations to simulate
        int NumOfYear = 1005;

        int i = 0;
        // Run simulation for specified number of generations
        while(NumOfYear >0){
            NumOfYear--;
            i++;
            System.out.println("Year " + i);

            test = gameOfLife(test);
            printBoard(test);

        }
    }
    
    // Print the current state of the board
    public static void printBoard(int [][] aa) {
        for(int i = 0; i < aa.length; i++) {
            System.out.print("[");
            for(int j = 0; j < aa[i].length; j++) {
                System.out.print(aa[i][j]);
            }
            System.out.println("]");
        }
        System.out.println("");
    }
    
    // Calculate next generation based on Conway's Game of Life rules
    public static int[][] gameOfLife(int[][] board) {
        int [][] retVal = new int[board.length][board[0].length];
        // Iterate through each cell
        for(int i = 0; i < board.length; i++) {
            for(int j = 0; j < board[i].length; j++) {
                // Count live neighbors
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
                    if(board[i][j-1] == 1) {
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
                //bottom
                if(i != board.length-1) {
                    if(board[i+1][j] == 1) {
                        liveNeg++;
                    }                
                }
                
                // Apply Conway's Game of Life rules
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
                    // Any dead cell with exactly three live neighbors becomes a live cell
                    if(liveNeg == 3) {
                        retVal[i][j] = 1;
                    }
                }

            }
        }
        return retVal;
    }

    // Recursive helper function (currently unused)
    public static int[][] recusFunction(int [][] board, int i, int j, int [][] tempMap) {
        //how to search

        return board;
    }
}
