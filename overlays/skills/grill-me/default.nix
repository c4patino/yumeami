{...}: final: prev: {
  # grill-me is the skill users invoke by name; it only tells the agent to load
  # grilling, which holds the interview and is the one the model picks up on
  # its own.
  grill-me-skill = final.callPackage ./package.nix {
    skill = "grill-me";
    description = "Agent skill that starts a relentless interview to sharpen a plan or design";
  };
  grilling-skill = final.callPackage ./package.nix {
    skill = "grilling";
    description = "Agent skill that grills the user about a plan, decision, or idea";
  };
}
