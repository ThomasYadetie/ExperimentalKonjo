public class Node {
	
	public static void main(String[] args) {
		Graph<Integer> g = new Graph<Integer>();
		/*
		g.addEdge(0, 1, false);
		g.addEdge(1, 2, false);
		g.addEdge(2, 3, false);
		g.addEdge(1, 3, false);
		g.addEdge(1, 4, false);
		
		*/
		
		g.addEdge(0, 1, false);
		g.addEdge(0, 2, false);
		g.addEdge(0, 3, false);

		g.addEdge(1, 4, false);
		
		
		//System.out.println(g.toString());	
		//System.out.println(g.DFSUtil(0));
		
        String str = "geekss   or@geekss";
        String[] arrOfStr = str.split(" ");
        for (String a : arrOfStr)
            System.out.println(a);
	}
}
