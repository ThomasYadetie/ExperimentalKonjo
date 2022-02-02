
public class CandyCrush {
    public static void main(String[] args) {
        int [][] b = {
            {110,5,112,113,114},
            {210,211,5,213,214},
            {310,311,3,313,314},
            {410,411,412,5,414},
            {5,1,512,3,3},
            {610,4,1,613,614},
            {710,1,2,713,714},
            {810,1,2,1,1},
            {1,1,2,2,2},
            {4,1,4,4,1014}};
        printTable(candyCrush(b));
    }

    public static int[][] candyCrush(int[][] board) {
    int rowMax = board.length, colMax = board[0].length;
    boolean todo = false;
    // printTable(board);
    for (int row = 0; row < rowMax; ++row) {
        for (int col = 0; col + 2 < colMax; ++col) {
            int currValue = Math.abs(board[row][col]);
            if (currValue != 0 && currValue == Math.abs(board[row][col+1]) && currValue == Math.abs(board[row][col+2])) {
                board[row][col] = board[row][col+1] = board[row][col+2] = -currValue;
                todo = true;
            }
        }
    }
    for (int row = 0; row + 2 < rowMax; ++row) {
        for (int col = 0; col < colMax; ++col) {
            int currValue = Math.abs(board[row][col]);
            if (currValue != 0 && currValue == Math.abs(board[row+1][col]) && currValue == Math.abs(board[row+2][col])) {
                board[row][col] = board[row+1][col] = board[row+2][col] = -currValue;
                todo = true;
            }
        }
    }

    for (int col = 0; col < colMax; ++col) {
        int wr = rowMax - 1;
        for (int row = rowMax-1; row >= 0; --row)
            if (board[row][col] > 0)
                board[wr--][col] = board[row][col];
        while (wr >= 0)
            board[wr--][col] = 0;
    }

    return todo ? candyCrush(board) : board;
}
    public static void printTable(int[][] a) {
        for(int i = 0; i < a.length; i++)
        {
            for(int j = 0; j < a[i].length; j++)
            {
                System.out.print(a[i][j] + " ");
            }
            System.out.println();
        }
    }
}