import java.util.ArrayList;

public class CountComponents {

	public static void main(String[] args) {
		// [[0,1],[1,2],[0,2],[3,4]]
		int[][] arr = { { 0, 1 }, { 0, 2 }, {1,2} };
		System.out.println(countComponents(5, arr));
	}
	
    public static int countComponents(int n, int[][] edges) {
    	if(n == 0 || edges.length == 0)
    	{
    		return 0;
    	}
    	if(n == 1)
    	{
    		return 1;
    	}
    	ArrayList<ArrayList<Integer>> ed = new ArrayList<ArrayList<Integer>>();

		for(int j = 1; j < edges.length; j++)
		{
	    	ArrayList<Integer> yy = new ArrayList<Integer>();    	
	    	yy.add(edges[j][0]);
			yy.add(edges[j][1]);
			ed.add(yy);
		}
    	ArrayList<ArrayList<Integer>> graph = new ArrayList<ArrayList<Integer>>();
    	ArrayList<Integer> tt = new ArrayList<Integer>();    	
    	tt.add(edges[0][0]);
		tt.add(edges[0][1]);
		graph.add(tt);
    	for(int i = 0; i < graph.size(); i ++)
    	{
    		for(int j = 0; j < ed.size(); j++)
    		{
    			if(ed.size() == 0)
    			{
    				break;
    			}
    			if(graph.get(i).contains(ed.get(j).get(0)))
    			{
    				if(!graph.get(i).contains(ed.get(j).get(1)))
    				{
    					graph.get(i).add(ed.get(j).get(1));
    					ed.remove(j);
    					j--;
    				}
    				else
    				{
    					ed.remove(j);
    					j--;
    				}
    			}
    			else
    			{
    				boolean found = true;
    		    	for(int k = 0; k < graph.size(); k ++)
    		    	{
    	    			if(graph.get(k).contains(ed.get(j).get(0)))
    	    			{
    	    				if(!graph.get(k).contains(ed.get(j).get(1)))
    	    				{
    	    					graph.get(k).add(ed.get(j).get(1));
    	    					ed.remove(j);
    	    					j--;
    	    				}
    	    				else
    	    				{
    	    					ed.remove(j);
    	    					j--;
    	    				}
    	    				found = false;
    	    			}
    		    	}
    		    	if(found)
    		    	{
        		    	ArrayList<Integer> temp = new ArrayList<Integer>();
        		    	temp.add(ed.get(j).get(0));
        		    	temp.add(ed.get(j).get(1));
    					ed.remove(j);
    					j--;
        				graph.add(temp);
    		    	}
    			}
    		}
    		if(graph.size() == n) {
    			break;
    		}
    		System.out.println(graph);
    	}
    	return graph.size();
    }
}
